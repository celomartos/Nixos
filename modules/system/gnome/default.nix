{ pkgs, ... }:

{
  # GNOME
  services.desktopManager.gnome.enable = true;

  # Não instalar a coleção de aplicativos
  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;

  # Utilitários básicos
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
