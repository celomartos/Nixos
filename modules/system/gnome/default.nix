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
    gnome-control-center
    gnomeExtensions.appindicator
    gnomeExtensions.blur-my-shell
    gnomeExtensions.dash-to-dock
  ];

  # Não utilizar GDM
  services.displayManager.gdm.enable = false;
}
