{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.userSettings.appearance;
in
{
  options.userSettings.appearance.enable = lib.mkEnableOption "user appearance configuration";

  config = lib.mkMerge [
    {
      fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        texlivePackages.opensans
        noto-fonts
        texlivePackages.droid
        texlivePackages.roboto
        nerd-fonts.monaspace
        inter
      ];

      environment.systemPackages = with pkgs; [
        (papirus-icon-theme.override { color = "black"; })
        graphite-cursors
        tela-icon-theme
        faba-mono-icons
        nwg-look
        qt6Packages.qt6ct
        libsForQt5.qt5ct
        kdePackages.kcolorscheme
        gtk3
        gtk4
        libsForQt5.qtstyleplugin-kvantum
        qt6Packages.qtstyleplugin-kvantum
      ];
    }
    (lib.mkIf cfg.enable {
      environment.sessionVariables = {
        XCURSOR_THEME = "graphite-dark";
        XCURSOR_SIZE = "24";
        XCURSOR_PATH = [ "${pkgs.graphite-cursors}/share/icons" ];
      };

      environment.etc."xdg/gtk-3.0/settings.ini".text = ''
        [Settings]
        gtk-icon-theme-name=Papirus-Dark
        gtk-cursor-theme-name=graphite-dark
        gtk-cursor-theme-size=24
      '';

      environment.etc."xdg/gtk-4.0/settings.ini".text = ''
        [Settings]
        gtk-icon-theme-name=Papirus-Dark
        gtk-cursor-theme-name=graphite-dark
        gtk-cursor-theme-size=24
      '';
    })
  ];
}
