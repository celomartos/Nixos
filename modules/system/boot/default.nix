{ lib, pkgs, ... }:

{
  boot = {
    loader.systemd-boot.enable = lib.mkForce false;
    loader.efi.canTouchEfiVariables = true;
    loader.timeout = 0;
    extraSystemdUnitPaths = [ "/usr/lib/systemd/system" ];
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    #Kernel Params
    #kernelPackages = pkgs.linuxPackages;
    #kernelPackages = pkgs.linuxPackages_latest;
    #kernelPackages = pkgs.linuxPackages_testing;
    kernelPackages = pkgs.linuxPackages_cachyos;
    kernelModules = [ "tcp_bbr" ];
    consoleLogLevel = 3;

    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=false"
      "systemd.show_status=false"
      "amd_pstate=active"
      "preempt=full"
      "transparent_hugepage=madvise"
      "nowatchdog"

      #Risk kernel parameter
      "mitigations=off"
    ];

    kernel.sysctl = {
      "vm.swappiness" = 150;
      "vm.page-cluster" = 0;
      "vm.vfs_cache_pressure" = 50;
      "vm.dirty_bytes" = 268435456; # 256MB
      "vm.dirty_background_bytes" = 67108864; # 64MB
      "kernel.nmi_watchdog" = 0;
      "net.core.netdev_max_backlog" = 4096;
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.core.default_qdisc" = "fq";
    };

  };

  environment.systemPackages = [ pkgs.sbctl ];
}
