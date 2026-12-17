{ lib, pkgs, ... }:

let
  emptyStringArray = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
in

{
  services.desktopManager.gnome.enable = true;

  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;

  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
  ];

  environment.systemPackages = with pkgs; [
    gnome-software
    gnome-disk-utility
    baobab
    gnome-boxes
    gnome-control-center
    nautilus
    file-roller
    gnome-text-editor
    gnome-tweaks
    gnome-system-monitor

    gnomeExtensions.appindicator
    gnomeExtensions.blur-my-shell
    gnomeExtensions.dash-to-dock
  ];

  services.displayManager.gdm.enable = true;

  # Dconf
  programs.dconf = {
    enable = true;

    profiles.user.databases = [
      {
        settings = {
          # Window Manager
          "org/gnome/desktop/wm/keybindings" = {
            close = [ "<Super>q" ];

            cycle-windows = emptyStringArray;
            cycle-windows-backward = emptyStringArray;

            move-to-workspace-1 = [ "<Super>1" ];
            move-to-workspace-2 = [ "<Super>2" ];
            move-to-workspace-3 = [ "<Super>3" ];
            move-to-workspace-4 = [ "<Super>4" ];
            move-to-workspace-5 = [ "<Super>5" ];

            switch-to-workspace-1 = [ "<Alt>1" ];
            switch-to-workspace-2 = [ "<Alt>2" ];
            switch-to-workspace-3 = [ "<Alt>3" ];
            switch-to-workspace-4 = [ "<Alt>4" ];
            switch-to-workspace-5 = [ "<alt>5" ];
          };

          # Media Keys
          "org/gnome/settings-daemon/plugins/media-keys" = {
            custom-keybindings = [
              "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
              "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/"
              "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/"
              "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom3/"
            ];

            help = emptyStringArray;
            www = [ "<Super>n" ];
          };

          # Custom Shortcuts
          "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
            binding = "<Super>t";
            command = "kitty";
            name = "Kitty";
          };

          "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1" = {
            binding = "<Super>e";
            command = "nautilus --new-window";
            name = "Nautilus";
          };

          "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2" = {
            binding = "<Super>d";
            command = "./.local/bin/sunbird";
            name = "Discord";
          };

          "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom3" = {
            binding = "<Shift><Control>n";
            command = "brave-origin --incognito";
            name = "Brave Incognito";
          };

          # GNOME Shell
          "org/gnome/shell/keybindings" = {
            focus-active-notification = emptyStringArray;
            show-screenshot-ui = [ "<Super>f" ];

            switch-to-application-1 = emptyStringArray;
            switch-to-application-2 = emptyStringArray;
            switch-to-application-3 = emptyStringArray;
            switch-to-application-4 = emptyStringArray;

            toggle-application-view = [ "<Alt>Escape" ];
          };
        };
      }
    ];
  };
}
