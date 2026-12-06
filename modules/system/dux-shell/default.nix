{ config, pkgs, ... }:

{
  programs.dux-shell = {
    enable = true;
    systemd = {
      enable = true;
      restartIfChanged = true;
    };
  };
  programs.dux-search = {
    enable = true;
    systemd = {
      enable = true;
      target = "default.target";
    };
  };

  services.displayManager.dux-greeter = {
    enable = true;
    compositor = {
      name = "hyprland";
      customConfig = ''
        hl.env("DMS_RUN_GREETER", "1")
        hl.config({ ecosystem = { no_update_news = true }, cursor = { enable_hyprcursor = false } })
        hl.config({
          misc = { force_default_wallpaper = -1, disable_hyprland_logo = true, vrr = 0 },
          cursor = { hide_on_key_press = true },
          render = { direct_scanout = true },
        })
        hl.env("XCURSOR_THEME", "graphite-dark")
        hl.env("XCURSOR_SIZE", "24")
        hl.env("XCURSOR_PATH", "${pkgs.graphite-cursors}/share/icons")
      '';
    };
    configHome = config.users.users.celin.home;
  };
}
