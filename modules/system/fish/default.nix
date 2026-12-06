{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.userSettings.fish;
in
{
  options.userSettings.fish.enable = lib.mkEnableOption "Fish shell configuration";

  config = lib.mkMerge [
    {
      users.defaultUserShell = pkgs.fish;
      programs.fish.enable = true;
    }
    (lib.mkIf cfg.enable {
      programs.fish.interactiveShellInit = lib.mkAfter ''
        set -g fish_greeting

        alias sl 'ls'
        alias nrs 'sudo nixos-rebuild switch --impure --flake .#nixos'
        alias nclear 'sudo nix-collect-garbage -d'
        alias nlg 'sudo nixos-rebuild list-generations'

        function fish_prompt
          set_color "#FFFFFF"
          if test "$PWD" = "$HOME"
            echo -n "in ~"
          else
            echo -n "in "(basename $PWD)
          end
          set_color normal
          echo -n " >_ "
        end

        function extract
          switch $argv[1]
            case '*.tar.gz' '*.tgz'
              tar -xzf $argv[1]
            case '*.tar.xz' '*.txz'
              tar -xJf $argv[1]
            case '*.tar.bz2' '*.tbz2'
              tar -xjf $argv[1]
            case '*.tar.zst' '*.tzst'
              tar --zstd -xf $argv[1]
            case '*.tar'
              tar -xf $argv[1]
            case '*.zip'
              unzip $argv[1]
            case '*.7z'
              7z x $argv[1]
            case '*.rar'
              unrar x $argv[1]
            case '*'
              echo "Formato não suportado: $argv[1]"
              return 1
          end
        end

      '';
    })
  ];
}
