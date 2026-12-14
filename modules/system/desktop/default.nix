{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  security.polkit = {
    enable = true;
    enablePkexecWrapper = true;
  };

  xdg.portal.extraPortals = [
  pkgs.xdg-desktop-portal-gtk
];

  hardware.amdgpu.initrd.enable = true;
  environment.sessionVariables.GSK_RENDERER = "gl";

  services.ratbagd.enable = true;
  services.gnome.gnome-keyring.enable = true;
}
