{ pkgs, ... }:

{
  services.desktopManager.gnome.enable = true;

  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;

  environment.systemPackages = with pkgs; [
    gnome-software
    gnome-disk-utility
    baobab
    gnome-boxes
    gnome-control-center
    nautilus
    file-roller

    gnomeExtensions.appindicator
    gnomeExtensions.blur-my-shell
    gnomeExtensions.dash-to-dock
  ];

  services.displayManager.gdm.enable = true;
}
