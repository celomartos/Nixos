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
  options.userSettings.terminal.enable = lib.mkEnableOption "Terminal configuration";

  config = lib.mkMerge [
    {
      environment.systemPackages = with pkgs; [
        kitty
        btop
        psmisc
      ];

      users.defaultUserShell = pkgs.bashInteractive;
      users.users.celin.shell = pkgs.bashInteractive;

      programs.bash = {
        enable = true;

        completion.enable = true;
        blesh.enable = true;
      };

    }

    (lib.mkIf cfg.enable {
      # Terminal padrão
      environment.sessionVariables.TERMINAL = "kitty";

      xdg.terminal-exec = {
        enable = true;
        settings = {
          default = [ "kitty.desktop" ];
        };
      };

      # Kitty
      environment.etc."xdg/kitty/kitty.conf".text = ''
        shell_integration disabled
        confirm_os_window_close -1
        enable_audio_bell no

        font_family MonaspiceNe Nerd Font Mono
        font_size 12
        background #000000
        background_opacity 0.7
        background_blur 1
        remember_window_size no
        tab_bar_edge bottom
        tab_bar_style powerline
        tab_powerline_style slanted
        tab_bar_min_tabs 2
        active_tab_foreground #000000
        active_tab_background #ffffff
        active_tab_font_style bold
        inactive_tab_foreground #a1a1aa
        inactive_tab_background #27272a
        tab_bar_background #18181b
      '';

      # Bash
      programs.bash = {
        shellAliases = {
          sl = "ls";
          nrs = "sudo nixos-rebuild switch --impure --flake .#nixos";
          nclear = "sudo nix-collect-garbage -d";
          nlg = "sudo nixos-rebuild list-generations";
        };

        interactiveShellInit = lib.mkAfter ''

          HISTCONTROL=erasedups
          HISTTIMEFORMAT='%T  '

          # Kitty shell integration
          if test -n "$KITTY_INSTALLATION_DIR"; then
            export KITTY_SHELL_INTEGRATION="enabled"
            source "$KITTY_INSTALLATION_DIR/shell-integration/bash/kitty.bash"
          fi

          # Prompt
          PS1='\t[\[\e[38;5;51m\]\u\[\e[0m\]\\$\[\e[38;5;51m\]\h\[\e[0m\]]\[\e[37m\] in\[\e[0m\] \w >_ '

          # Extract archives
          extract() {
            if [[ $# -ne 1 ]]; then
              echo "Uso: extract <arquivo>"
              return 1
            fi

            case "$1" in
              *.tar.gz|*.tgz)
                tar -xzf "$1"
                ;;
              *.tar.xz|*.txz)
                tar -xJf "$1"
                ;;
              *.tar.bz2|*.tbz2)
                tar -xjf "$1"
                ;;
              *.tar.zst|*.tzst)
                tar --zstd -xf "$1"
                ;;
              *.tar)
                tar -xf "$1"
                ;;
              *.zip)
                unzip "$1"
                ;;
              *.7z)
                7z x "$1"
                ;;
              *.rar)
                unrar x "$1"
                ;;
              *)
                echo "Formato não suportado: $1"
                return 1
                ;;
            esac
          }
        '';
      };
    })
  ];
}
