{ pkgs, lib, ... }:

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

  environment.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "qt6ct";
    QT_QPA_PLATFORM = "wayland;xcb";
  };

  hardware.amdgpu.initrd.enable = true;
  environment.sessionVariables.GSK_RENDERER = "vulkan";

  services.ratbagd.enable = true;
  services.gnome.gnome-keyring.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

}
