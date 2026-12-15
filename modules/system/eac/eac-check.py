"""Runtime checks for the NixOS CachyOS EAC boot entry.

Run with sudo while booted through the CachyOS EAC entry. A PASS means the
local check could verify the condition; it is not a guarantee of EAC acceptance.
"""

import argparse
import hashlib
import json
import os
import re
import shlex
import struct
import subprocess
import sys

EFI_GLOBAL = "8be4df61-93ca-11d2-aa0d-00e098032b8c"
EFI_VARS = "/sys/firmware/efi/efivars"
TPM_EVENT_LOG = "/sys/kernel/security/tpm0/binary_bios_measurements"

EV_IPL = 0x0000000D
EV_EFI_BOOT_SERVICES_APPLICATION = 0x80000003
EV_EFI_VARIABLE_AUTHORITY = 0x800000E0
EV_EFI_ACTION = 0x80000007
EV_NO_ACTION = 0x00000003

PCR_REPLAY_INDICES = (4, 7, 9, 12)

PASS, WARN, FAIL, UNKNOWN = "PASS", "WARN", "FAIL", "UNKNOWN"
SYMBOL = {PASS: "✓", WARN: "!", FAIL: "✗", UNKNOWN: "?"}

HASH_ALGORITHMS = {
    0x0004: "sha1",
    0x000B: "sha256",
    0x000C: "sha384",
    0x000D: "sha512",
}


class Report:
    def __init__(self):
        self.results = []

    def add(self, check_id, name, status, detail):
        self.results.append({
            "id": check_id,
            "check": name,
            "status": status,
            "detail": detail,
        })


def read_file(path, mode="r"):
    try:
        with open(path, mode) as handle:
            return handle.read()
    except FileNotFoundError:
        return None


def efi_variable(name):
    path = os.path.join(EFI_VARS, f"{name}-{EFI_GLOBAL}")
    data = read_file(path, "rb")
    # efivarfs prepends four bytes of EFI variable attributes.
    return None if data is None or len(data) < 4 else data[4:]


def normalize_efi_path(path):
    return path.replace("/", "\\").rstrip("\\").lower()


def parse_boot_option(number):
    data = efi_variable(f"Boot{number:04X}")
    if data is None or len(data) < 8:
        return None, None

    try:
        _attributes, path_length = struct.unpack_from("<IH", data, 0)
        description_end = 6
        while (
            description_end + 1 < len(data)
            and data[description_end:description_end + 2] != b"\0\0"
        ):
            description_end += 2

        if description_end + 1 >= len(data):
            return None, None

        path_start = description_end + 2
        path_end = path_start + path_length
        if path_end > len(data):
            return None, None

        description = data[6:description_end].decode(
            "utf-16le", errors="replace"
        )
        device_path = data[path_start:path_end]
        paths = []
        offset = 0

        while offset + 4 <= len(device_path):
            node_type, node_subtype, node_length = struct.unpack_from(
                "<BBH", device_path, offset
            )
            if node_length < 4 or offset + node_length > len(device_path):
                break

            # Media Device Path / File Path node.
            if node_type == 0x04 and node_subtype == 0x04:
                value = device_path[offset + 4:offset + node_length]
                paths.append(
                    value.decode("utf-16le", errors="replace").split("\0", 1)[0]
                )

            if node_type == 0x7F:
                break
            offset += node_length

        return description, "".join(paths) or None
    except (struct.error, UnicodeError):
        return None, None


def parse_tcg2_event_log(data):
    """Parse and validate a TCG2 crypto-agile event log."""
    legacy_header_size = 8 + 20

    if len(data) < legacy_header_size + 4:
        raise ValueError("event log is truncated before the Spec ID event")

    pcr_index, event_type = struct.unpack_from("<II", data, 0)
    if pcr_index != 0 or event_type != EV_NO_ACTION:
        raise ValueError("first event is not a valid Spec ID event")

    # The legacy SHA-1 digest of the Spec ID event must be zero-filled.
    if data[8:28] != bytes(20):
        raise ValueError("Spec ID event legacy digest is not zero-filled")

    # The first event uses the legacy TCG_PCR_EVENT format. Its EventSize
    # field starts at byte 28, immediately after the 20-byte SHA-1 digest.
    spec_size = struct.unpack_from("<I", data, legacy_header_size)[0]
    spec_start = legacy_header_size + 4
    spec_end = spec_start + spec_size

    if spec_end > len(data):
        raise ValueError("Spec ID event exceeds the event log size")

    spec = data[spec_start:spec_end]
    if not spec.startswith(b"Spec ID Event03"):
        raise ValueError("event log is not a TCG2 crypto-agile log")

    # Signature(16), platformClass(4), four version/size bytes,
    # numberOfAlgorithms(4), and vendorInfoSize(1).
    if len(spec) < 29:
        raise ValueError("Spec ID event is truncated")

    algorithm_count = struct.unpack_from("<I", spec, 24)[0]
    if algorithm_count == 0:
        raise ValueError("Spec ID event contains no hash algorithms")

    digest_sizes = {}
    cursor = 28

    for _ in range(algorithm_count):
        if cursor + 4 > len(spec):
            raise ValueError("invalid digest algorithm table")

        algorithm, digest_size = struct.unpack_from("<HH", spec, cursor)
        cursor += 4

        if algorithm in digest_sizes:
            raise ValueError(f"duplicate hash algorithm 0x{algorithm:04x}")
        if digest_size == 0:
            raise ValueError(
                f"invalid digest size for algorithm 0x{algorithm:04x}"
            )

        digest_sizes[algorithm] = digest_size

    if cursor >= len(spec):
        raise ValueError("Spec ID event is missing vendorInfoSize")

    vendor_size = spec[cursor]
    cursor += 1
    if cursor + vendor_size != len(spec):
        raise ValueError("invalid Spec ID vendor information size")

    offset = spec_end
    events = []

    while offset < len(data):
        if len(data) - offset < 12:
            raise ValueError("truncated TCG2 event header")

        pcr, event_type, digest_count = struct.unpack_from("<III", data, offset)
        offset += 12
        digests = {}

        for _ in range(digest_count):
            if offset + 2 > len(data):
                raise ValueError("truncated event digest algorithm")

            algorithm = struct.unpack_from("<H", data, offset)[0]
            offset += 2
            digest_size = digest_sizes.get(algorithm)

            if digest_size is None:
                raise ValueError(
                    f"unknown hash algorithm in event: 0x{algorithm:04x}"
                )
            if offset + digest_size > len(data):
                raise ValueError("truncated event digest")
            if algorithm in digests:
                raise ValueError(
                    f"duplicate digest algorithm in event: 0x{algorithm:04x}"
                )

            digests[algorithm] = data[offset:offset + digest_size]
            offset += digest_size

        if offset + 4 > len(data):
            raise ValueError("truncated event data length")

        event_size = struct.unpack_from("<I", data, offset)[0]
        offset += 4

        if offset + event_size > len(data):
            raise ValueError("truncated event data")

        event_data = data[offset:offset + event_size]
        offset += event_size

        events.append({
            "pcr": pcr,
            "type": event_type,
            "digests": digests,
            "data": event_data,
        })

    return events


def efi_image_path(event_data):
    # EFI_IMAGE_LOAD_EVENT: three UINT64 values followed by device-path length.
    if len(event_data) < 32:
        return None

    path_length = struct.unpack_from("<Q", event_data, 24)[0]
    device_path = event_data[32:32 + path_length]
    if len(device_path) != path_length:
        return None

    parts = []
    offset = 0

    while offset + 4 <= len(device_path):
        node_type, node_subtype, node_length = struct.unpack_from(
            "<BBH", device_path, offset
        )
        if node_length < 4 or offset + node_length > len(device_path):
            break

        if node_type == 0x04 and node_subtype == 0x04:
            raw = device_path[offset + 4:offset + node_length]
            parts.append(
                raw.decode("utf-16le", errors="replace").split("\0", 1)[0]
            )

        if node_type == 0x7F:
            break
        offset += node_length

    return "".join(parts) or None


def event_text(data):
    return data.decode("utf-16le", errors="replace").rstrip("\0")


def variable_event_name(data):
    # UEFI_VARIABLE_DATA: vendor GUID, name length, data length, UTF-16 name, value.
    if len(data) < 32:
        return None

    name_length, _value_length = struct.unpack_from("<QQ", data, 16)
    end = 32 + 2 * name_length
    if end > len(data):
        return None

    return data[32:end].decode("utf-16le", errors="replace").rstrip("\0")


def check_boot_path(report, args):
    current = efi_variable("BootCurrent")
    if current is None or len(current) < 2:
        report.add(
            "boot-path", "Current UEFI entry", UNKNOWN,
            "BootCurrent is not available; run under UEFI",
        )
        return

    number = struct.unpack_from("<H", current, 0)[0]
    description, path = parse_boot_option(number)
    expected = normalize_efi_path(args.loader_path)
    actual = normalize_efi_path(path or "")

    if actual == expected:
        report.add(
            "boot-path", "Current UEFI entry", PASS,
            f"Boot{number:04X} {description!r} → {path}",
        )
    else:
        report.add(
            "boot-path", "Current UEFI entry", FAIL,
            f"Boot{number:04X} {description!r} points to "
            f"{path or 'unknown path'}; expected {args.loader_path}",
        )


def check_secure_boot(report):
    secure_boot = efi_variable("SecureBoot")
    setup_mode = efi_variable("SetupMode")

    if (
        secure_boot is None or len(secure_boot) < 1
        or setup_mode is None or len(setup_mode) < 1
    ):
        report.add(
            "secure-boot", "UEFI Secure Boot", UNKNOWN,
            "SecureBoot/SetupMode variables unavailable or malformed",
        )
        return

    enabled = secure_boot[0] == 1
    user_mode = setup_mode[0] == 0

    if enabled and user_mode:
        report.add(
            "secure-boot", "UEFI Secure Boot", PASS,
            "enabled and in User Mode",
        )
    else:
        report.add(
            "secure-boot", "UEFI Secure Boot", FAIL,
            f"SecureBoot={secure_boot[0]}, SetupMode={setup_mode[0]} "
            "(expected 1 and 0)",
        )


def check_tpm(report):
    major = read_file("/sys/class/tpm/tpm0/tpm_version_major")
    if major is None:
        report.add("tpm", "TPM 2.0", FAIL, "no TPM found at /sys/class/tpm/tpm0")
    elif major.strip() == "2":
        report.add("tpm", "TPM 2.0", PASS, "TPM 2.0 detected by the kernel")
    else:
        report.add("tpm", "TPM 2.0", FAIL, f"detected version: {major.strip()}")


def sha256_file(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.digest()


def check_file_integrity(report, args):
    files = [
        (
            "bootloader", "Bootloader on ESP", args.bootloader,
            os.path.join(args.esp, "EFI/cachyos-eac/systemd-bootx64.efi"),
        ),
        (
            "kernel-copy", "Kernel on ESP", args.kernel,
            os.path.join(args.esp, "EFI/cachyos-eac/vmlinuz"),
        ),
        (
            "initrd-copy", "Initrd on ESP", args.initrd,
            os.path.join(args.esp, "EFI/cachyos-eac/initrd"),
        ),
    ]

    for check_id, name, source, installed in files:
        try:
            source_hash = sha256_file(source)
            installed_hash = sha256_file(installed)
        except OSError as error:
            report.add(
                check_id, name, FAIL,
                f"could not read the artifact or the ESP copy: {error}",
            )
            continue

        if source_hash == installed_hash:
            report.add(
                check_id, name, PASS,
                "ESP copy is identical to the NixOS generation artifact",
            )
        else:
            report.add(
                check_id, name, FAIL,
                f"ESP copy differs from the expected artifact: {installed}",
            )


def check_signatures(report, args):
    for check_id, name, binary in [
        ("kernel-signature", "Kernel signature", args.kernel),
        ("bootloader-signature", "Bootloader signature", args.bootloader),
    ]:
        try:
            result = subprocess.run(
                [args.sbverify, "--cert", args.certificate, binary],
                text=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                check=False,
                timeout=30,
            )
        except (OSError, subprocess.TimeoutExpired) as error:
            report.add(
                check_id, name, UNKNOWN,
                f"could not run sbverify: {error}",
            )
            continue

        if result.returncode == 0:
            report.add(
                check_id, name, PASS,
                "valid signature with the configured CachyOS certificate",
            )
        else:
            detail = result.stdout.strip().splitlines()
            report.add(
                check_id, name, FAIL,
                detail[-1] if detail else "signature verification failed",
            )


def command_line_tokens():
    command_line = (read_file("/proc/cmdline") or "").strip()
    try:
        tokens = shlex.split(command_line)
    except ValueError:
        tokens = command_line.split()
    return command_line, tokens


def check_running_kernel(report, args):
    release = os.uname().release
    if release == args.kernel_release:
        report.add("kernel-release", "Running kernel", PASS, release)
    else:
        report.add(
            "kernel-release", "Running kernel", FAIL,
            f"{release}; expected {args.kernel_release}",
        )

    _command_line, tokens = command_line_tokens()
    options = dict(token.split("=", 1) for token in tokens if "=" in token)
    actual_init = options.get("init")

    if not actual_init:
        report.add(
            "nixos-init", "EAC specialization init", FAIL,
            "init= parameter missing from the command line",
        )
    else:
        # Avoid embedding the toplevel path in eac-check, which would create
        # a circular reference in the specialization closure.
        expected_init = args.init
        if expected_init is None:
            booted_system = os.path.realpath("/run/booted-system")
            candidate = os.path.join(booted_system, "init")
            if os.path.isfile(candidate):
                expected_init = candidate
            else:
                report.add(
                    "nixos-init", "EAC specialization init", UNKNOWN,
                    "could not resolve /run/booted-system/init to compare with the current init=",
                )

        if expected_init is not None:
            if os.path.realpath(actual_init) == os.path.realpath(expected_init):
                report.add(
                    "nixos-init", "EAC specialization init", PASS,
                    actual_init,
                )
            else:
                report.add(
                    "nixos-init", "EAC specialization init", FAIL,
                    f"init={actual_init}; expected {expected_init}",
                )

    required = [
        "lockdown=integrity",
        "module.sig_enforce=1",
        "iommu.passthrough=0",
    ]
    missing = [option for option in required if option not in tokens]

    if missing:
        report.add(
            "kernel-parameters", "EAC parameters", FAIL,
            f"missing: {', '.join(missing)}",
        )
    else:
        report.add(
            "kernel-parameters", "EAC parameters", PASS,
            "lockdown, module signing, and IOMMU configured",
        )


def check_lockdown(report):
    value = read_file("/sys/kernel/security/lockdown")
    if value is None:
        report.add(
            "lockdown", "Kernel Lockdown", FAIL,
            "securityfs does not expose /sys/kernel/security/lockdown",
        )
        return

    match = re.search(r"\[(\w+)\]", value)
    mode = match.group(1) if match else "unknown"

    if mode in ("integrity", "confidentiality"):
        report.add("lockdown", "Kernel Lockdown", PASS, f"active mode: {mode}")
    else:
        report.add("lockdown", "Kernel Lockdown", FAIL, f"active mode: {mode}")


def check_kexec(report):
    value = (read_file("/proc/sys/kernel/kexec_load_disabled") or "").strip()
    if value == "1":
        report.add("kexec", "Kexec disabled", PASS, "kernel.kexec_load_disabled = 1")
    elif value:
        report.add("kexec", "Kexec disabled", FAIL, f"kernel.kexec_load_disabled = {value}")
    else:
        report.add("kexec", "Kexec disabled", UNKNOWN, "sysctl unavailable; could not confirm")


def check_bpf_lsm(report):
    value = read_file("/sys/kernel/security/lsm")
    if value is None:
        report.add("bpf-lsm", "BPF LSM", UNKNOWN, "could not read active LSM list")
        return

    active = value.strip().split(",")
    if "bpf" in active:
        report.add("bpf-lsm", "BPF LSM", PASS, f"active LSMs: {', '.join(active)}")
    else:
        report.add(
            "bpf-lsm", "BPF LSM", FAIL,
            f"BPF is not active; LSMs: {', '.join(active) or 'unavailable'}",
        )


def check_modules(report):
    _command_line, tokens = command_line_tokens()
    if "module.sig_enforce=1" not in tokens:
        report.add(
            "module-signatures", "Module signatures", FAIL,
            "module.sig_enforce=1 is not on the command line",
        )
        return

    tainted_value = read_file("/proc/sys/kernel/tainted")
    if tainted_value is None:
        report.add(
            "module-signatures", "Module signatures", UNKNOWN,
            "could not read /proc/sys/kernel/tainted",
        )
        return

    try:
        unsigned_taint = bool(int(tainted_value.strip()) & (1 << 13))
    except ValueError:
        report.add(
            "module-signatures", "Module signatures", UNKNOWN,
            "kernel taint value is malformed",
        )
        return

    unsigned = []
    modules_dir = "/sys/module"

    try:
        with os.scandir(modules_dir) as scan:
            entries = sorted(scan, key=lambda entry: entry.name)
    except OSError as error:
        report.add(
            "module-signatures", "Module signatures", UNKNOWN,
            f"could not inspect loaded modules: {error}",
        )
        return

    for entry in entries:
        try:
            if not entry.is_dir(follow_symlinks=True):
                continue
            taint = read_file(os.path.join(entry.path, "taint"))
        except (FileNotFoundError, NotADirectoryError):
            # The module may have been unloaded while scanning.
            continue
        except OSError as error:
            report.add(
                "module-signatures", "Module signatures", UNKNOWN,
                f"could not inspect module {entry.name}: {error}",
            )
            return

        if taint and "E" in taint:
            unsigned.append(entry.name)

    if unsigned or unsigned_taint:
        detail = (
            f"modules with taint E: {', '.join(unsigned)}"
            if unsigned
            else "the kernel recorded an unsigned module load during this boot"
        )
        report.add("module-signatures", "Module signatures", FAIL, detail)
    else:
        report.add(
            "module-signatures", "Module signatures", PASS,
            "enforcement active and no unsigned modules loaded",
        )


def check_iommu(report):
    _command_line, tokens = command_line_tokens()
    forced = [
        token for token in tokens
        if token in (
            "iommu=pt",
            "iommu=off",
            "iommu.passthrough=1",
            "amd_iommu=pt",
            "amd_iommu=off",
            "intel_iommu=off",
        )
    ]

    if forced:
        report.add(
            "iommu", "IOMMU", FAIL,
            f"incompatible parameter: {' '.join(forced)}",
        )
        return

    iommu_dir = "/sys/class/iommu"
    groups_dir = "/sys/kernel/iommu_groups"

    if not os.path.isdir(iommu_dir) or not os.listdir(iommu_dir):
        report.add("iommu", "IOMMU", FAIL, "no active IOMMU controller at /sys/class/iommu")
        return

    identity = []
    group_count = 0

    if os.path.isdir(groups_dir):
        group_names = os.listdir(groups_dir)
        group_names.sort(
            key=lambda value: (not value.isdigit(), int(value) if value.isdigit() else value)
        )

        for group in group_names:
            group_count += 1
            group_type = (
                read_file(f"{groups_dir}/{group}/type") or ""
            ).strip()

            if group_type == "identity":
                devices_dir = f"{groups_dir}/{group}/devices"
                devices = (
                    os.listdir(devices_dir)
                    if os.path.isdir(devices_dir)
                    else []
                )
                identity.extend(devices or [f"group {group}"])

    if identity:
        report.add(
            "iommu", "IOMMU", WARN,
            "active, but there are devices/groups in the identity domain: "
            + ", ".join(identity),
        )
    elif group_count:
        report.add(
            "iommu", "IOMMU", PASS,
            f"controller active; {group_count} groups without identity domain",
        )
    else:
        report.add(
            "iommu", "IOMMU", WARN,
            "controller detected, but IOMMU groups are not exposed by sysfs",
        )


def parse_pcrread_output(output):
    """Parse and validate the YAML-like output from tpm2_pcrread."""
    values = {}
    current_bank = None

    for line in output.splitlines():
        bank_match = re.fullmatch(
            r"\s*([A-Za-z0-9_-]+)\s*:\s*",
            line,
        )

        if bank_match:
            current_bank = bank_match.group(1).lower().replace("-", "")
            continue

        pcr_match = re.fullmatch(
            r"\s*(\d+)\s*:\s*(?:0x)?([0-9a-fA-F]+)\s*",
            line,
        )

        if pcr_match and current_bank is not None:
            pcr_index = int(pcr_match.group(1))
            digest_hex = pcr_match.group(2)

            if len(digest_hex) % 2:
                raise ValueError("TPM returned an invalid hexadecimal PCR value")

            key = (current_bank, pcr_index)
            if key in values:
                raise ValueError(
                    f"duplicate PCR value: {current_bank} PCR {pcr_index}"
                )

            values[key] = bytes.fromhex(digest_hex)

    return values


def replay_pcr(events, pcr_index, algorithm_id):
    """Recalculate one PCR from its event digests in event-log order."""
    algorithm = HASH_ALGORITHMS.get(algorithm_id)
    if algorithm is None:
        raise ValueError(f"unsupported hash algorithm: 0x{algorithm_id:04x}")

    digest_size = hashlib.new(algorithm).digest_size
    value = bytes(digest_size)
    event_count = 0

    for event_number, event in enumerate(events, start=1):
        if event["pcr"] != pcr_index or event["type"] == EV_NO_ACTION:
            continue

        digest = event["digests"].get(algorithm_id)
        if digest is None:
            raise ValueError(
                f"event #{event_number} on PCR {pcr_index} "
                f"is missing its {algorithm} digest"
            )

        if len(digest) != digest_size:
            raise ValueError(
                f"event #{event_number} on PCR {pcr_index} "
                f"has an invalid {algorithm} digest size"
            )

        value = hashlib.new(algorithm, value + digest).digest()
        event_count += 1

    if event_count == 0:
        raise ValueError(f"no extendable events found for PCR {pcr_index}")

    return value, event_count


def check_pcr_replay(report, events, args):
    """Compare replayed event-log PCRs against the current TPM PCRs."""
    relevant_events = [
        event for event in events
        if event["pcr"] in PCR_REPLAY_INDICES
        and event["type"] != EV_NO_ACTION
    ]

    bank_ids = sorted({
        algorithm_id
        for event in relevant_events
        for algorithm_id in event["digests"]
    })

    if not bank_ids:
        report.add(
            "pcr-replay", "TPM PCR replay", UNKNOWN,
            "no usable hash banks found for PCRs 4, 7, 9 and 12",
        )
        return

    for algorithm_id in bank_ids:
        algorithm = HASH_ALGORITHMS.get(algorithm_id)

        if algorithm is None:
            report.add(
                f"pcr-replay-bank-{algorithm_id:04x}",
                "PCR replay hash bank",
                UNKNOWN,
                f"unsupported hash algorithm ID: 0x{algorithm_id:04x}",
            )
            continue

        expected_values = {}
        event_counts = {}

        for pcr_index in PCR_REPLAY_INDICES:
            check_id = f"pcr-replay-{algorithm}-{pcr_index}"
            check_name = f"PCR {pcr_index} replay ({algorithm})"

            try:
                expected, count = replay_pcr(
                    events,
                    pcr_index,
                    algorithm_id,
                )
            except ValueError as error:
                report.add(check_id, check_name, UNKNOWN, str(error))
                continue

            expected_values[pcr_index] = expected
            event_counts[pcr_index] = count

        if not expected_values:
            continue

        selection = (
            f"{algorithm}:"
            + ",".join(str(index) for index in expected_values)
        )

        try:
            result = subprocess.run(
                [args.tpm2_pcrread, selection],
                text=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                check=False,
                timeout=15,
            )
        except (OSError, subprocess.TimeoutExpired) as error:
            for pcr_index in expected_values:
                report.add(
                    f"pcr-replay-{algorithm}-{pcr_index}",
                    f"PCR {pcr_index} replay ({algorithm})",
                    UNKNOWN,
                    f"could not read current TPM PCR values: {error}",
                )
            continue

        if result.returncode != 0:
            details = result.stdout.strip().splitlines()
            error_detail = (
                "; ".join(details[-3:])
                if details
                else f"tpm2_pcrread exited with code {result.returncode}"
            )

            for pcr_index in expected_values:
                report.add(
                    f"pcr-replay-{algorithm}-{pcr_index}",
                    f"PCR {pcr_index} replay ({algorithm})",
                    UNKNOWN,
                    error_detail,
                )
            continue

        try:
            actual_values = parse_pcrread_output(result.stdout)
        except ValueError as error:
            for pcr_index in expected_values:
                report.add(
                    f"pcr-replay-{algorithm}-{pcr_index}",
                    f"PCR {pcr_index} replay ({algorithm})",
                    UNKNOWN,
                    f"invalid tpm2_pcrread output: {error}",
                )
            continue

        for pcr_index, expected in expected_values.items():
            check_id = f"pcr-replay-{algorithm}-{pcr_index}"
            check_name = f"PCR {pcr_index} replay ({algorithm})"
            actual = actual_values.get((algorithm, pcr_index))

            if actual is None:
                report.add(
                    check_id,
                    check_name,
                    UNKNOWN,
                    "tpm2_pcrread did not return this PCR value",
                )
            elif len(actual) != len(expected):
                report.add(
                    check_id,
                    check_name,
                    UNKNOWN,
                    "TPM returned a PCR value with an unexpected digest size",
                )
            elif actual == expected:
                report.add(
                    check_id,
                    check_name,
                    PASS,
                    f"{event_counts[pcr_index]} events replayed; "
                    "calculated value matches the TPM",
                )
            else:
                report.add(
                    check_id,
                    check_name,
                    FAIL,
                    f"PCR mismatch: replay={expected.hex()}, TPM={actual.hex()}",
                )


def check_measured_boot(report, args):
    try:
        raw_log = read_file(TPM_EVENT_LOG, "rb")
    except PermissionError:
        report.add(
            "measured-boot", "Measured Boot (TPM PCRs)", UNKNOWN,
            "TPM log requires root; run sudo eac-check",
        )
        return
    except OSError as error:
        report.add(
            "measured-boot", "Measured Boot (TPM PCRs)", UNKNOWN,
            f"could not read TPM event log: {error}",
        )
        return

    if raw_log is None:
        report.add(
            "measured-boot", "Measured Boot (TPM PCRs)", FAIL,
            f"log not found: {TPM_EVENT_LOG}",
        )
        return

    try:
        events = parse_tcg2_event_log(raw_log)
    except (ValueError, struct.error) as error:
        report.add(
            "measured-boot", "Measured Boot (TPM PCRs)", UNKNOWN,
            f"could not parse the log: {error}",
        )
        return

    # Recalculate PCRs from the event log and compare them with the live TPM.
    check_pcr_replay(report, events, args)

    expected_loader = normalize_efi_path(args.loader_path)
    expected_kernel = normalize_efi_path(args.kernel_loader_path)

    pcr4_paths = [
        normalize_efi_path(efi_image_path(event["data"]) or "")
        for event in events
        if (
            event["pcr"] == 4
            and event["type"] == EV_EFI_BOOT_SERVICES_APPLICATION
        )
    ]

    loader_measured = expected_loader in pcr4_paths
    kernel_measured = expected_kernel in pcr4_paths

    command_line, _tokens = command_line_tokens()
    command_line_measured = any(
        event["pcr"] == 12
        and event["type"] == EV_IPL
        and event_text(event["data"]).strip() == command_line
        for event in events
    )

    # Compare the expected initrd hash with the event digests in PCR 9.
    initrd_data = read_file(args.initrd, "rb")
    initrd_measured = False

    if initrd_data is not None:
        expected_hashes = {}
        for algorithm, name in HASH_ALGORITHMS.items():
            try:
                expected_hashes[algorithm] = hashlib.new(name, initrd_data).digest()
            except ValueError:
                continue

        initrd_measured = any(
            event["pcr"] == 9
            and any(
                event["digests"].get(algorithm) == digest
                for algorithm, digest in expected_hashes.items()
            )
            for event in events
        )

    missing = []
    if not loader_measured:
        missing.append("bootloader not found in PCR 4")
    if not kernel_measured:
        missing.append("kernel not found in PCR 4")
    if not command_line_measured:
        missing.append("current command line not found in PCR 12")
    if not initrd_measured:
        missing.append("expected initrd hash not found in PCR 9")

    if missing:
        report.add(
            "measured-boot", "Measured Boot (TPM PCRs)", WARN,
            "; ".join(missing),
        )
    else:
        report.add(
            "measured-boot", "Measured Boot (TPM PCRs)", PASS,
            "bootloader and kernel in PCR 4, cmdline in PCR 12, and initrd in PCR 9",
        )

    db_authority = any(
        event["pcr"] == 7
        and event["type"] == EV_EFI_VARIABLE_AUTHORITY
        and variable_event_name(event["data"]) == "db"
        for event in events
    )

    if db_authority:
        report.add(
            "secure-boot-authority", "Secure Boot authority in TPM", PASS,
            "firmware recorded a db variable authorization event in PCR 7",
        )
    else:
        report.add(
            "secure-boot-authority", "Secure Boot authority in TPM", WARN,
            "no db event found in PCR 7; some firmwares do not record this information",
        )

    dma_disabled = any(
        event["pcr"] == 7
        and event["type"] == EV_EFI_ACTION
        and b"DMA Protection Disabled" in event["data"]
        for event in events
    )

    if dma_disabled:
        report.add(
            "preboot-dma",
            "Firmware DMA protection",
            WARN,
            "firmware recorded 'DMA Protection Disabled' in the TPM log",
        )
    else:
        # Absence of the disable event does not prove DMA protection is enabled.
        report.add(
            "preboot-dma",
            "Firmware DMA protection",
            UNKNOWN,
            "no 'DMA Protection Disabled' event was found, but the TPM log "
            "does not positively confirm that pre-boot DMA protection is enabled",
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", required=True, help="EAC kernel image in the Nix store")
    parser.add_argument("--initrd", required=True, help="EAC initrd in the Nix store")
    parser.add_argument("--bootloader", required=True, help="signed systemd-boot in the Nix store")
    parser.add_argument("--certificate", required=True, help="expected CachyOS certificate")
    parser.add_argument("--kernel-release", required=True, help="expected uname -r")
    parser.add_argument(
        "--init",
        default=None,
        help="expected path to init (optional; default: /run/booted-system/init)",
    )
    parser.add_argument("--esp", required=True, help="ESP mount point")
    parser.add_argument("--sbverify", required=True, help="path to sbverify")
    parser.add_argument(
        "--tpm2-pcrread",
        required=True,
        help="path to tpm2_pcrread",
    )
    parser.add_argument(
        "--loader-path",
        default=r"\EFI\cachyos-eac\systemd-bootx64.efi",
    )
    parser.add_argument(
        "--kernel-loader-path",
        default=r"\EFI\cachyos-eac\vmlinuz",
    )
    parser.add_argument("--json", action="store_true", help="print the result as JSON")
    args = parser.parse_args()

    report = Report()
    check_boot_path(report, args)
    check_secure_boot(report)
    check_tpm(report)
    check_file_integrity(report, args)
    check_signatures(report, args)
    check_running_kernel(report, args)
    check_lockdown(report)
    check_kexec(report)
    check_bpf_lsm(report)
    check_modules(report)
    check_iommu(report)
    check_measured_boot(report, args)

    if args.json:
        print(json.dumps(report.results, indent=2, ensure_ascii=False))
    else:
        width = max((len(item["check"]) for item in report.results), default=0)
        for item in report.results:
            print(
                f"{SYMBOL[item['status']]} {item['status']:<7} "
                f"{item['check']:<{width}}  {item['detail']}"
            )

        failures = sum(item["status"] == FAIL for item in report.results)
        warnings = sum(
            item["status"] in (WARN, UNKNOWN) for item in report.results
        )
        print(f"\nResult: {failures} failure(s), {warnings} warning(s).")
        print(
            "This diagnostic checks published local requirements; "
            "it does not guarantee EAC acceptance."
        )

    sys.exit(1 if any(item["status"] == FAIL for item in report.results) else 0)


if __name__ == "__main__":
    main()

