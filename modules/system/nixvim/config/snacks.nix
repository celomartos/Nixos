{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    # Snacks: dashboard, picker, Explorer and trash history.
    programs.nixvim.plugins = {
      snacks = {
        enable = true;
        settings = {
          bigfile.enabled = false;
          notifier.enabled = false;
          quickfile.enabled = false;
          statuscolumn.enabled = false;
          words.enabled = false;

          picker.layout.preset = "telescope";

          picker.sources.explorer.layout = {
            preset = "sidebar";
            preview = false;
            layout = {
              width = 28;
              min_width = 28;
            };
          };

          picker.sources.explorer.win.input.keys."<Esc>" = false;
          picker.sources.explorer.win.list.keys = {
            "<C-t>" = false;
            "<Esc>" = false;
          };
          picker.sources.explorer.win.preview.keys."<Esc>" = false;

          explorer = {
            enabled = true;
            replace_netrw = true;
            trash = true;
          };

          dashboard = {
            enabled = true;
            width = 62;
            row = null;
            col = null;
            pane_gap = 4;

            preset = {
              keys = [
                {
                  icon = " ";
                  key = "f";
                  desc = "Find File";
                  action = ":lua Snacks.picker.files()";
                }
                {
                  icon = " ";
                  key = "n";
                  desc = "New File";
                  action = ":ene | startinsert";
                }
                {
                  icon = " ";
                  key = "g";
                  desc = "Find Text";
                  action = ":lua Snacks.picker.grep()";
                }
                {
                  icon = " ";
                  key = "r";
                  desc = "Recent Files";
                  action = ":lua Snacks.picker.recent()";
                }
                {
                  icon = "󰉼 ";
                  key = "t";
                  desc = "Themes";
                  action = ":NixvimThemePicker";
                }
                {
                  icon = " ";
                  key = "s";
                  desc = "Restore Session";
                  action = ":lua require('persistence').load()";
                }
                {
                  icon = " ";
                  key = "q";
                  desc = "Quit";
                  action = ":qa";
                }
              ];
            };

            sections = [
              {
                section = "header";
                padding = 2;
              }
              {
                text = [
                  {
                    __raw = "{ '— Nixvim Foda —', hl = 'Comment' }";
                  }
                ];
                align = "center";
                padding = 1;
              }
              {
                icon = " ";
                title = "Atalhos";
                section = "keys";
                indent = 2;
                padding = 1;
              }
              {
                icon = " ";
                title = "Arquivos Recentes";
                section = "recent_files";
                indent = 2;
                padding = 1;
                limit = 5;
              }
              {
                icon = " ";
                title = "Projetos";
                section = "projects";
                indent = 2;
                padding = 1;
                limit = 4;
              }

              # Rodapé decorativo: não depende do lazy.nvim.
              {
                text = [
                  {
                    __raw = "{ 'Neovim • NixOS', hl = 'Comment' }";
                  }
                ];
                align = "center";
                padding = 1;
              }
            ];
          };
        };
      };
    };
  };
}
