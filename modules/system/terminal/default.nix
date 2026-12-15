{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.userSettings.terminal;
in
{
  options.userSettings.terminal.enable = lib.mkEnableOption "Kitty terminal configuration";

  config = lib.mkMerge [
    { environment.systemPackages = [ pkgs.kitty ]; }
    (lib.mkIf cfg.enable {
      environment.sessionVariables.TERMINAL = "kitty";
      environment.etc."xdg/kitty/kitty.conf".text = ''
        font_family MonaspiceNe Nerd Font Mono
        font_size 12
        background #000000
        background_opacity 0.7
        background_blur 1
        remember_window_size yes
        tab_bar_edge bottom
        tab_bar_style powerline
        tab_powerline_style slanted
        tab_bar_min_tabs 2
        active_tab_foreground #000000
        active_tab_background #ffffff
        active_tab_font_style bold
        inactive_tab_foreground #a1a1aa
        inactive_tab_background #27272a
        inactive_tab_font_style normal
        tab_bar_background #18181b
      '';
    })
  ];
}
