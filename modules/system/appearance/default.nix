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
        bibata-cursors
        qt6Packages.qt6ct
        libsForQt5.qt5ct
        kdePackages.kcolorscheme
        libsForQt5.qtstyleplugin-kvantum
        qt6Packages.qtstyleplugin-kvantum
        adwaita-qt
        adwaita-qt6
      ];
    }
  ];
}
