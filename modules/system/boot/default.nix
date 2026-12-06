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

    kernelPackages = pkgs.linuxPackages_cachyos;
    kernelModules = [ "tcp_bbr" ];
    consoleLogLevel = 3;
    plymouth = {
      enable = true;
      theme = "bgrt";
    };

  };

  environment.systemPackages = [ pkgs.sbctl ];
}
