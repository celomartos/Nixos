{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.amdgpu.initrd.enable = true;

  # ydotool daemon
  systemd.user.services.ydotoold = {
    description = "ydotool daemon";
    wantedBy = [ "default.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.ydotool}/bin/ydotoold --socket-path=%t/.ydotool_socket";
      Restart = "on-failure";
    };
  };

  services.ratbagd.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  programs.dux-shell = {
    enable = true;

    systemd = {
      enable = true; # Systemd service for auto-start
      restartIfChanged = true; # Auto-restart dms.service when dms-shell changes
    };
  };

  programs.dux-search = {
    enable = true;

    # Systemd service configuration
    systemd = {
      enable = true; # Enable systemd user service
      target = "default.target"; # Start with user session
    };
  };

  security.polkit.enablePkexecWrapper = true;

  services.displayManager.dms-greeter = {
    enable = true;

    compositor = {
      name = "hyprland";

      customConfig = ''
                hl.env("DMS_RUN_GREETER", "1")

                hl.config({
                  ecosystem = {
                    no_update_news = true,
                  },

                  cursor = {
                    enable_hyprcursor = false,
                  },
                })

                hl.config({
        	misc = {
        		force_default_wallpaper = -1,
        		disable_hyprland_logo = true,
        		vrr = 0,
        	},

        	cursor = {
        		hide_on_key_press = true,
        	},

        	render = {
        		direct_scanout = true,
        	},
        })


                hl.env("XCURSOR_THEME", "graphite-dark")
                hl.env("XCURSOR_SIZE", "24")
                hl.env("XCURSOR_PATH", "${pkgs.graphite-cursors}/share/icons")
      '';
    };

    configHome = "/home/celin";
  };

  services.gnome.gnome-keyring.enable = true;

  programs.thunar = {
    enable = true;

    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
      thunar-media-tags-plugin
    ];
  };

  services.gvfs.enable = true;
  services.tumbler.enable = true;
}
