{
  config,
  lib,
  pkgs,
  ...
}:

let
  eacPackages = pkgs.linuxPackages_cachyos-eac-bin;

  # Binário original assinado pela CachyOS.
  eacSignedBootloader = "${eacPackages.signedBootloader}/systemd-bootx64.efi.signed";
  eacCertificate = eacPackages.signedBootloader.certificate;
in
{
  # ============================================================
  # EAC SPECIALISATION
  # ============================================================

  specialisation.eac.configuration =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      kernelConfig = config.boot.kernelPackages.kernel.config;
      kernel = config.boot.kernelPackages.kernel;

      # O arquivo do CachyOS não contém os índices depmod exigidos pelo stage 2.
      # Esta árvore de módulos existe somente na especialização EAC.
      eacKernelModuleTree =
        pkgs.runCommand "cachyos-eac-modules-indexed"
          {
            nativeBuildInputs = [ pkgs.kmod ];
          }
          ''
            moduleDir="$out/lib/modules/${kernel.modDirVersion}"
            mkdir -p "$moduleDir"
            cp -rs \
              ${kernel.modules}/lib/modules/${kernel.modDirVersion}/. \
              "$moduleDir/"
            depmod -b "$out" ${kernel.modDirVersion}
          '';

      missingOptions = builtins.filter (option: !kernelConfig.isYes option) [
        "EFI_STUB"
        "MODULES"
        "MODULE_SIG"
        "KEXEC_CORE"
        "SECURITYFS"
        "SECURITY_LOCKDOWN_LSM"
        "SECURITY_LANDLOCK"
        "SECURITY_YAMA"
        "INTEGRITY"
        "BPF_LSM"
      ];

      # ----------------------------------------------------------
      # EAC CHECK
      # ----------------------------------------------------------

      eacCheckProgram = pkgs.writers.writePython3Bin "eac-check" {
        flakeIgnore = [
          "E501"
          "W503"
          "W391"
        ];
      } (builtins.readFile ./eac-check.py);

      checkKernel = "${kernel}/${config.system.boot.loader.kernelFile}";
      checkInitrd = "${config.system.build.initialRamdisk}/${config.system.boot.loader.initrdFile}";
      checkBootloader = eacSignedBootloader;
      checkCertificate = eacCertificate;

      eacCheck = pkgs.writeShellScriptBin "eac-check" ''
        exec ${lib.getExe eacCheckProgram} \
          --kernel ${lib.escapeShellArg checkKernel} \
          --initrd ${lib.escapeShellArg checkInitrd} \
          --bootloader ${lib.escapeShellArg checkBootloader} \
          --certificate ${lib.escapeShellArg checkCertificate} \
          --kernel-release ${lib.escapeShellArg kernel.modDirVersion} \
          --esp ${lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint} \
          --sbverify ${lib.escapeShellArg "${pkgs.sbsigntool}/bin/sbverify"} \
          --tpm2-pcrread ${lib.escapeShellArg "${pkgs.tpm2-tools}/bin/tpm2_pcrread"} \
          --loader-path ${lib.escapeShellArg "\\EFI\\cachyos-eac\\systemd-bootx64.efi"} \
          --kernel-loader-path ${lib.escapeShellArg "\\EFI\\cachyos-eac\\vmlinuz"} \
          "$@"
      '';

    in
    {
      hardware.cpu.amd.ryzen-smu.enable = lib.mkForce false;

      boot.kernelModules = lib.mkAfter [
        "vfat"
        "nf_tables"
      ];

      # Kernel oficial pré-assinado da CachyOS.
      boot.kernelPackages = lib.mkForce (
        pkgs.linuxPackages_cachyos-eac-bin.extend (
          final: prev: {
            cpupower = pkgs.linuxPackages.cpupower;
          }
        )
      );

      # Não incluir módulos externos sem assinatura confiável.
      boot.extraModulePackages = lib.mkForce [ ];

      # Árvore de módulos exclusiva da especialização EAC.
      system.modulesTree = lib.mkForce [ eacKernelModuleTree ];

      # Parâmetros exigidos pelo Easy Anti-Cheat.
      boot.kernelParams = lib.mkAfter [
        "lockdown=integrity"
        "module.sig_enforce=1"
        "intel_iommu=on"
        "iommu.passthrough=0"
        "sysctl.kernel.kexec_load_disabled=1"
      ];

      security.lsm = lib.mkForce [
        "landlock"
        "lockdown"
        "yama"
        "integrity"
        "bpf"
      ];

      # Disponibiliza o verificador somente quando a especialização EAC está ativa.
      environment.systemPackages = [ eacCheck ];

      # Verificações durante a avaliação do NixOS.
      assertions = [
        {
          assertion = missingOptions == [ ];
          message = ''
            O kernel EAC não possui todas as opções necessárias:
            ${lib.concatMapStringsSep ", " (option: "CONFIG_${option}") missingOptions}
          '';
        }
        {
          assertion = kernelConfig.isYes "INTEL_IOMMU" || kernelConfig.isYes "AMD_IOMMU";
          message = "O kernel EAC precisa de suporte IOMMU.";
        }
        {
          assertion = kernelConfig.isEnabled "TCG_TPM";
          message = "O kernel EAC precisa de suporte TPM.";
        }
      ];
    };

  # ============================================================
  # INSTALAÇÃO DOS ARQUIVOS NA ESP
  # ============================================================

  # Importante: a configuração da especialização também reavalia este módulo.
  # Por isso, a referência a config.specialisation.eac fica dentro do mkIf que
  # só é ativado no sistema principal, evitando procurar eac dentro de si mesma.
  system.activationScripts.installCachyosEac = lib.mkIf (!config.isSpecialisation) (
    let
      eacConfig = config.specialisation.eac.configuration;

      eacKernel = "${eacConfig.boot.kernelPackages.kernel}/${eacConfig.system.boot.loader.kernelFile}";
      eacInitrd = "${eacConfig.system.build.initialRamdisk}/${eacConfig.system.boot.loader.initrdFile}";
      eacToplevel = eacConfig.system.build.toplevel;

      # Mantém os parâmetros do NixOS, substituindo somente a lista de LSMs.
      eacKernelParams = lib.unique (
        (lib.filter (param: !(lib.hasPrefix "lsm=" param)) eacConfig.boot.kernelParams)
        ++ [
          "root=fstab"
          "lsm=landlock,lockdown,yama,integrity,bpf"
        ]
      );

      eacEntry = pkgs.writeText "cachyos-eac.conf" ''
        title NixOS (CachyOS EAC)
        linux /EFI/cachyos-eac/vmlinuz
        initrd /EFI/cachyos-eac/initrd
        options init=${eacToplevel}/init ${lib.concatStringsSep " " eacKernelParams}
        sort-key eac
      '';
    in
    lib.stringAfter [ "etc" ] ''
      # Executa em subshell para não contaminar os outros scripts de ativação.
      (
        set -euo pipefail

        esp=${lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint}

        # Confirma que a ESP está montada.
        if ! ${pkgs.util-linux}/bin/mountpoint -q "$esp"; then
          echo "EAC: partição EFI não está montada em $esp" >&2
          exit 1
        fi

        # Verifica as assinaturas originais antes de copiar.
        ${pkgs.sbsigntool}/bin/sbverify \
          --cert ${eacCertificate} \
          "${eacSignedBootloader}"

        ${pkgs.sbsigntool}/bin/sbverify \
          --cert ${eacCertificate} \
          "${eacKernel}"

        # Copia os arquivos sem modificar suas assinaturas.
        ${pkgs.coreutils}/bin/install -D -m0644 \
          "${eacSignedBootloader}" \
          "$esp/EFI/cachyos-eac/systemd-bootx64.efi.new"

        ${pkgs.coreutils}/bin/install -D -m0644 \
          "${eacKernel}" \
          "$esp/EFI/cachyos-eac/vmlinuz.new"

        ${pkgs.coreutils}/bin/install -D -m0644 \
          "${eacInitrd}" \
          "$esp/EFI/cachyos-eac/initrd.new"

        ${pkgs.coreutils}/bin/install -D -m0644 \
          "${eacEntry}" \
          "$esp/loader/entries/cachyos-eac.conf.new"

        # Publica os arquivos somente depois de todos estarem preparados.
        ${pkgs.coreutils}/bin/mv -f \
          "$esp/EFI/cachyos-eac/systemd-bootx64.efi.new" \
          "$esp/EFI/cachyos-eac/systemd-bootx64.efi"

        ${pkgs.coreutils}/bin/mv -f \
          "$esp/EFI/cachyos-eac/vmlinuz.new" \
          "$esp/EFI/cachyos-eac/vmlinuz"

        ${pkgs.coreutils}/bin/mv -f \
          "$esp/EFI/cachyos-eac/initrd.new" \
          "$esp/EFI/cachyos-eac/initrd"

        ${pkgs.coreutils}/bin/mv -f \
          "$esp/loader/entries/cachyos-eac.conf.new" \
          "$esp/loader/entries/cachyos-eac.conf"

        # Identifica automaticamente o disco e a partição da ESP.
        esp_device=$(
          ${pkgs.util-linux}/bin/findmnt -nro SOURCE --target "$esp"
        )
        esp_device=$(${pkgs.coreutils}/bin/readlink -f "$esp_device")

        esp_partition=$(
          ${pkgs.coreutils}/bin/cat \
            "/sys/class/block/$(${pkgs.coreutils}/bin/basename "$esp_device")/partition"
        )
        esp_parent=$(
          ${pkgs.util-linux}/bin/lsblk -nro PKNAME "$esp_device"
        )

        if [ -z "$esp_parent" ] || [ -z "$esp_partition" ]; then
          echo "EAC: não foi possível identificar o disco e a partição da ESP ($esp_device)" >&2
          exit 1
        fi

        # Registra o bootloader EAC sem alterar o BootOrder.
        efibootmgr=${pkgs.efibootmgr}/bin/efibootmgr
        if ! "$efibootmgr" -v | ${pkgs.gnugrep}/bin/grep -Fqi -- \
        '\EFI\cachyos-eac\systemd-bootx64.efi'; then
          "$efibootmgr" --create-only \
            --disk "/dev/$esp_parent" \
            --part "$esp_partition" \
            --label "CachyOS EAC" \
            --loader '\EFI\cachyos-eac\systemd-bootx64.efi'
        fi

        echo "EAC: arquivos de inicialização instalados."
      )
    ''
  );

  environment.systemPackages = [ pkgs.efibootmgr ];

  systemd.tmpfiles.rules = [
    "d /usr/lib 0755 root root -"
    "d /usr/lib/systemd 0755 root root -"
    "d /usr/lib/systemd/system 0755 root root -"
    "d /usr/lib/systemd/system/sockets.target.d 0755 root root -"

    # Easy Anti-Cheat
    "d /usr/local 0755 root root -"
    "d /usr/local/bin 0755 root root -"
  ];
}
