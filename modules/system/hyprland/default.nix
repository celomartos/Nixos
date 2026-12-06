{
  config,
  lib,
  pkgs,
  ...
}:

let
  userHome = config.users.users.celin.home;

  rawLua = code: { __lua = code; };

  toLua =
    value:
    if builtins.isAttrs value && value ? __lua then
      value.__lua
    else if builtins.isAttrs value then
      "{ "
      + lib.concatStringsSep ", " (lib.mapAttrsToList (name: item: "${name} = ${toLua item}") value)
      + " }"
    else if builtins.isList value then
      "{ " + lib.concatStringsSep ", " (map toLua value) + " }"
    else if builtins.isString value then
      builtins.toJSON value
    else if builtins.isBool value then
      lib.boolToString value
    else if builtins.isInt value || builtins.isFloat value then
      builtins.toString value
    else
      throw "Unsupported value in Hyprland Lua configuration: ${builtins.typeOf value}";

  call = name: args: "${name}(${lib.concatStringsSep ", " (map toLua args)})";
  tableCall = name: value: call name [ value ];

  monitorConfig = {
    output = "HDMI-A-1";
    mode = "1600x900@60";
    position = "0x0";
    scale = 1;
  };

  environment = {
    XCURSOR_THEME = "graphite-dark";
    XCURSOR_SIZE = "24";
    HYPRCURSOR_THEME = "graphite-dark";
    HYPRCURSOR_SIZE = "24";
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_TYPE = "wayland";
    XDG_SESSION_DESKTOP = "Hyprland";
    GDK_BACKEND = "wayland,x11,*";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_QPA_PLATFORMTHEME = "qt6ct";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    ELECTRON_ENABLE_WAYLAND = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  appearanceConfigs = [
    {
      general = {
        gaps_in = 4;
        gaps_out = 4;
        border_size = 1;
        col = {
          active_border = "rgba(ffffffff)";
          inactive_border = "rgba(00000000)";
        };
        resize_on_border = false;
        allow_tearing = true;
        layout = "dwindle";
      };
      decoration = {
        rounding = 12;
        active_opacity = 1.0;
        inactive_opacity = 0.9;
        shadow = {
          enabled = true;
          range = 18;
          render_power = 3;
          color = "rgba(00000066)";
        };
        blur = {
          enabled = true;
          size = 1;
          passes = 3;
          ignore_opacity = false;
          vibrancy = 0.15;
        };
      };
    }
    {
      dwindle = {
        preserve_split = true;
        smart_split = true;
        smart_resizing = true;
        permanent_direction_override = false;
      };
    }
    { master.new_status = "master"; }
    {
      misc = {
        force_default_wallpaper = -1;
        disable_hyprland_logo = true;
        vrr = 0;
      };
      cursor.hide_on_key_press = true;
      render.direct_scanout = 2;
    }
  ];

  curves = [
    {
      name = "md3_decel";
      settings = {
        type = "bezier";
        points = [
          [
            0.05
            0.7
          ]
          [
            0.1
            1.0
          ]
        ];
      };
    }
    {
      name = "quick";
      settings = {
        type = "bezier";
        points = [
          [
            0.15
            0.0
          ]
          [
            0.1
            1.0
          ]
        ];
      };
    }
    {
      name = "easeOutQuint";
      settings = {
        type = "bezier";
        points = [
          [
            0.23
            1.0
          ]
          [
            0.32
            1.0
          ]
        ];
      };
    }
    {
      name = "easy";
      settings = {
        type = "spring";
        mass = 1;
        stiffness = 300;
        damping = 24;
      };
    }
  ];

  animations = [
    {
      leaf = "windows";
      enabled = true;
      speed = 2.0;
      bezier = "md3_decel";
      style = "popin 92%";
    }
    {
      leaf = "fade";
      enabled = true;
      speed = 2.0;
      bezier = "quick";
    }
    {
      leaf = "workspaces";
      enabled = true;
      speed = 2.0;
      spring = "easy";
      style = "slidefade 10%";
    }
    {
      leaf = "layers";
      enabled = true;
      speed = 2.0;
      bezier = "easeOutQuint";
      style = "popin 96%";
    }
    {
      leaf = "fadeLayers";
      enabled = true;
      speed = 2.0;
      bezier = "quick";
    }
  ];

  inputConfig = {
    input = {
      kb_layout = "br";
      kb_variant = "abnt2";
      kb_options = "grp:ctrl_space_toggle";
      accel_profile = "flat";
      follow_mouse = 1;
      repeat_rate = 50;
      repeat_delay = 200;
    };
  };

  mainMod = "SUPER";
  screenshot = ''hyprshot --freeze -m region -o "$HOME/Pictures/Screenshots"'';
  screenshotMenu = "${userHome}/.config/rofi/scripts/screenshotmenu.sh";
  bootMenu = "${userHome}/.config/rofi/scripts/boot-menu.sh";
  dmsRestart = "dms systemd restart";
  fileManager = "thunar";
  browser = "brave-origin";
  anonymousBrowser = "brave-origin --incognito";
  discord = "flatpak run com.discordapp.Discord";
  spotlight = "dms ipc call spotlight open";
  clipboard = "dms ipc call clipboard open";
  powerMenu = "dms ipc call powermenu toggle";

  exec = command: rawLua "hl.dsp.exec_cmd(${toLua command})";
  action = command: rawLua command;

  keybinds = [
    {
      key = "${mainMod} + Q";
      value = action "hl.dsp.window.close()";
    }
    {
      key = "${mainMod} + SPACE";
      value = action "hl.dsp.window.fullscreen()";
    }
    {
      key = "${mainMod} + O";
      value = action ''hl.dsp.window.float({ action = "toggle" })'';
    }
    {
      key = "${mainMod} + H";
      value = action ''hl.dsp.focus({ direction = "left" })'';
    }
    {
      key = "${mainMod} + L";
      value = action ''hl.dsp.focus({ direction = "right" })'';
    }
    {
      key = "${mainMod} + K";
      value = action ''hl.dsp.focus({ direction = "up" })'';
    }
    {
      key = "${mainMod} + J";
      value = action ''hl.dsp.focus({ direction = "down" })'';
    }
    {
      key = "${mainMod} + SHIFT + H";
      value = action ''hl.dsp.window.move({ direction = "left" })'';
    }
    {
      key = "${mainMod} + SHIFT + L";
      value = action ''hl.dsp.window.move({ direction = "right" })'';
    }
    {
      key = "${mainMod} + SHIFT + K";
      value = action ''hl.dsp.window.move({ direction = "up" })'';
    }
    {
      key = "${mainMod} + SHIFT + J";
      value = action ''hl.dsp.window.move({ direction = "down" })'';
    }
  ]
  ++ (lib.concatMap
    (workspace: [
      {
        key = "ALT + ${toString workspace}";
        value = action "hl.dsp.focus({ workspace = ${toString workspace} })";
      }
      {
        key = "${mainMod} + ${toString workspace}";
        value = action "hl.dsp.window.move({ workspace = ${toString workspace} })";
      }
    ])
    [
      1
      2
      3
      4
      5
    ]
  )
  ++ [
    {
      key = "${mainMod} + F";
      value = exec screenshot;
    }
    {
      key = "${mainMod} + SHIFT + F";
      value = exec "bash ${screenshotMenu}";
    }
    {
      key = "${mainMod} + W";
      value = exec dmsRestart;
    }
    {
      key = "${mainMod} + T";
      value = exec "kitty";
    }
    {
      key = "${mainMod} + E";
      value = exec fileManager;
    }
    {
      key = "${mainMod} + N";
      value = exec browser;
    }
    {
      key = "CTRL + SHIFT + N";
      value = exec anonymousBrowser;
    }
    {
      key = "${mainMod} + D";
      value = exec discord;
    }
    {
      key = "${mainMod} + P";
      value = exec "hyprpicker -a";
    }
    {
      key = "CTRL + SHIFT + Escape";
      value = exec "kitty -e btop";
    }
    {
      key = "ALT + Escape";
      value = exec spotlight;
    }
    {
      key = "SUPER + V";
      value = exec clipboard;
    }
    {
      key = "SUPER + ALT + G";
      value = exec powerMenu;
    }
    {
      key = "${mainMod} + B";
      value = exec bootMenu;
    }
    {
      key = "${mainMod} + mouse:272";
      value = action "hl.dsp.window.drag()";
      options = {
        mouse = true;
      };
    }
    {
      key = "${mainMod} + mouse:273";
      value = action "hl.dsp.window.resize()";
      options = {
        mouse = true;
      };
    }
    {
      key = "XF86AudioNext";
      value = exec "playerctl next";
      options.locked = true;
    }
    {
      key = "XF86AudioPause";
      value = exec "playerctl play-pause";
      options.locked = true;
    }
    {
      key = "XF86AudioPlay";
      value = exec "playerctl play-pause";
      options.locked = true;
    }
    {
      key = "XF86AudioPrev";
      value = exec "playerctl previous";
      options.locked = true;
    }
    {
      key = "XF86AudioRaiseVolume";
      value = exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
      options = {
        locked = true;
        repeating = true;
      };
    }
    {
      key = "XF86AudioLowerVolume";
      value = exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
      options = {
        locked = true;
        repeating = true;
      };
    }
  ];

  layerRules = [
    {
      match.namespace = "^rofi$";
      animation = "popin 92%";
    }
    {
      match.namespace = "rofi";
      blur = true;
      ignore_alpha = 0.5;
    }
    {
      name = "hyprshot-no-animation";
      match.namespace = "^hyprpicker$";
      no_anim = true;
    }
    {
      name = "linux-wallpaperengine-fade";
      match.namespace = "^linux-wallpaperengine$";
      animation = "popin 80%";
    }
    {
      name = "linux-wallpaperengine-fade";
      match.namespace = "^linux-wallpaperengine$";
      animation = "fade";
    }
  ];

  windowRules = [
    {
      match.class = ".*";
      no_xdg_drags = true;
    }
    {
      name = "satty";
      match.class = "^com\\.gabm\\.satty$";
      size = [
        700
        700
      ];
      float = true;
      pin = true;
      center = true;
    }
    {
      name = "qView";
      match.class = "^com\\.interversehq\\.qView$";
      size = [
        700
        700
      ];
      float = true;
      pin = true;
      center = true;
    }
    {
      name = "thunar-rename-dialog";
      match = {
        class = "^thunar$";
        initial_title = "^Rename.*$";
      };
      float = true;
      center = true;
      size = [
        500
        180
      ];
    }
    {
      name = "thunar-attention-dialog";
      match = {
        class = "^thunar$";
        initial_title = "^Attention.*$";
      };
      float = true;
      center = true;
      size = [
        500
        180
      ];
      animation = "fade 76%";
    }
    {
      name = "steam-settings-dialog";
      match = {
        class = "^steam$";
        initial_title = "^Steam Settings$";
      };
      float = true;
      center = true;
    }
    {
      name = "steam-game-properties";
      match = {
        class = "^steam$";
        initial_title = "negative:^(Steam|Steam Settings)$";
      };
      float = true;
      size = [
        800
        650
      ];
      center = true;
      no_blur = true;
    }
    {
      name = "gtk-save-dialog";
      match = {
        class = "^xdg-desktop-portal-gtk$";
        initial_title = ".* wants to save$";
      };
      float = true;
      size = [
        800
        700
      ];
      center = true;
    }
    {
      name = "ark-extract-dialog";
      match = {
        class = "^org[.]kde[.]ark$";
        initial_title = "^Extract — Ark$";
      };
      float = true;
      size = [
        550
        550
      ];
      center = true;
    }
    {
      match.class = "^(org\\.gnome\\.)";
      border_size = 0;
      rounding = 12;
    }
    {
      match.class = "^(kitty)$";
      border_size = 0;
    }
    {
      match.class = "^(gnome-calculator)$";
      float = true;
    }
    {
      match.class = "^(blueman-manager)$";
      float = true;
    }
    {
      match.class = "^(org\\.gnome\\.Nautilus)$";
      float = true;
    }
    {
      match.class = "^(dev\\.duxlabs\\.shell)$";
      float = true;
    }
    {
      match.class = "^steam_app_.*";
      immediate = true;
    }
    {
      name = "fortnite-disable-direct-scanout";
      match = {
        class = "^gamescope$";
        initial_title = "^Fortnite$";
      };
      content = "none";
    }
  ];

  workspaceRules = map (workspace: {
    workspace = toString workspace;
    monitor = "HDMI-A-1";
  }) (lib.range 1 10);

  luaLines = [
    (tableCall "hl.monitor" monitorConfig)
  ]
  ++ map (
    name:
    call "hl.env" [
      name
      environment.${name}
    ]
  ) (builtins.attrNames environment)
  ++ [
    ''hl.on("hyprland.start", function()''
    ''hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")''
    ''hl.exec_cmd("systemctl --user start hyprpolkitagent")''
    ''hl.exec_cmd("kbuildsycoca6")''
    "end)"
    (tableCall "hl.config" inputConfig)
    (tableCall "hl.config" (builtins.head appearanceConfigs))
    (tableCall "hl.config" { animations.enabled = true; })
  ]
  ++ map (
    curve:
    call "hl.curve" [
      curve.name
      curve.settings
    ]
  ) curves
  ++ map (animation: tableCall "hl.animation" animation) animations
  ++ map (tableCall "hl.config") (builtins.tail appearanceConfigs)
  ++ map (tableCall "hl.workspace_rule") workspaceRules
  ++ map (
    bind:
    call "hl.bind" (
      [
        bind.key
        bind.value
      ]
      ++ lib.optional (bind ? options) bind.options
    )
  ) keybinds
  ++ map (tableCall "hl.layer_rule") layerRules
  ++ map (tableCall "hl.window_rule") windowRules;

  generatedLua =
    lib.concatStringsSep "\n" (
      map (line: "    " + line) (lib.concatMap (line: lib.splitString "\n" line) luaLines)
    )
    + "\n";

  hyprlandPackages = with pkgs; [
    hyprcursor
    hyprpolkitagent
    rofi
    ydotool
    wev
    awww
    linux-wallpaperengine
    hyprpicker
    hyprshot
    grim
    slurp
    satty
  ];
in
{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  environment.systemPackages = hyprlandPackages;

  systemd.user.services.ydotoold = {
    description = "ydotool daemon";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.ydotool}/bin/ydotoold --socket-path=%t/.ydotool_socket";
      Restart = "on-failure";
    };
  };

  system.activationScripts.hyprlandLuaConfig = lib.stringAfter [ "users" ] ''
    hypr_config_dir="${userHome}/.config/hypr"
    install -d -o celin -g users -m 755 "$hypr_config_dir"
    hypr_lua_tmp="$hypr_config_dir/.hyprland.lua.nixos-tmp"
    cat > "$hypr_lua_tmp" <<'NIXOS_HYPRLAND_LUA'
    ${generatedLua}
    NIXOS_HYPRLAND_LUA
    chown celin:users "$hypr_lua_tmp"
    chmod 644 "$hypr_lua_tmp"
    mv -f "$hypr_lua_tmp" "$hypr_config_dir/hyprland.lua"
  '';
}
