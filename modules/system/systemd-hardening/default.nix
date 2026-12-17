{ ... }:

{
  systemd.services = {
    NetworkManager.serviceConfig = {
      # NetworkManager runs as root and already has upstream sandboxing.
      # Keep kernel tunables/modules writable for networking operations.
      # Keep ProtectSystem=true and ProtectHome=read-only from upstream.
      NoNewPrivileges = true;
      LockPersonality = true;
    };

    NetworkManager-dispatcher.serviceConfig = {
      NoNewPrivileges = true;
      PrivateTmp = true;

      # Keep /etc and /var writable for dispatcher scripts and resolvconf.
      ProtectSystem = true;
      ProtectHome = true;

      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;

      LockPersonality = true;
      RestrictSUIDSGID = true;
      RestrictRealtime = true;
    };

    ModemManager.serviceConfig = {
      # ModemManager communicates through modem device nodes and modem
      # protocols. It does not need to modify /etc or kernel tunables.
      ProtectSystem = "full";

      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;

      LockPersonality = true;
      RestrictSUIDSGID = true;
      RestrictRealtime = true;
      RestrictNamespaces = true;
    };

    accounts-daemon.serviceConfig = {
      # Keep home directories accessible for per-user account metadata/icons.
      # NoNewPrivileges does not remove privileges the daemon already holds.
      NoNewPrivileges = true;

      ProtectKernelLogs = true;
      ProtectClock = true;
      ProtectHostname = true;

      RestrictSUIDSGID = true;
    };

    nscd.serviceConfig = {
      # NixOS already configures User/Group=nscd, ProtectSystem=strict,
      # PrivateTmp, ProtectHome=read-only, NoNewPrivileges,
      # RestrictSUIDSGID and RemoveIPC.

      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;

      LockPersonality = true;
      RestrictRealtime = true;
      PrivateDevices = true;
      RestrictNamespaces = true;

      # NSS sockets, DNS resolution and myhostname netlink.
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
        "AF_NETLINK"
      ];
    };

    systemd-importd.serviceConfig = {
      # Keep /var writable for machine, portable and extension images.
      # PrivateDevices is omitted for loop devices.
      # RestrictSUIDSGID is omitted because imported images may contain
      # SUID/SGID files and upstream provides CAP_FSETID.

      ProtectSystem = "full";
      ProtectHome = true;
      PrivateTmp = true;

      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
    };

    ratbagd.serviceConfig = {
      # Gaming mouse daemon requires /dev/hidraw*.
      # AF_NETLINK is required for udev hotplug monitoring.
      # AF_UNIX is required for system D-Bus communication.

      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;

      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;

      LockPersonality = true;
      RestrictSUIDSGID = true;
      RestrictRealtime = true;
      RestrictNamespaces = true;

      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_NETLINK"
      ];

      SystemCallArchitectures = "native";
    };

    dnsproxy.serviceConfig = {
      # NixOS already enables DynamicUser, RestrictAddressFamilies,
      # SystemCallFilter, MemoryDenyWriteExecute and NoNewPrivileges.

      PrivateDevices = true;

      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
    };

    bolt.serviceConfig = {
      # ProtectKernelTunables is intentionally omitted:
      # boltd needs writable sysfs attributes to authorize Thunderbolt devices.

      NoNewPrivileges = true;

      ProtectKernelLogs = true;
      ProtectClock = true;
      ProtectHostname = true;

      LockPersonality = true;
      RestrictSUIDSGID = true;
    };

    geoclue.serviceConfig = {
      ProtectKernelLogs = true;
      ProtectClock = true;
      ProtectHostname = true;

      LockPersonality = true;
      RestrictSUIDSGID = true;
      RemoveIPC = true;
    };

    systemd-rfkill.serviceConfig = {
      # Upstream provides NoNewPrivileges and StateDirectory=systemd/rfkill.
      # ProtectSystem=strict preserves writes to the StateDirectory.
      # PrivateDevices is intentionally omitted for /dev/rfkill access.
      # AF_UNIX is required by sd_notify(); no AF_NETLINK is needed.

      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;

      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;

      LockPersonality = true;
      RestrictSUIDSGID = true;
      RestrictRealtime = true;
      RestrictNamespaces = true;

      MemoryDenyWriteExecute = true;
      SystemCallArchitectures = "native";

      RestrictAddressFamilies = [
        "AF_UNIX"
      ];
    };
  };
}
