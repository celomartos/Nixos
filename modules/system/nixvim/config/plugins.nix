{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim.plugins = {
      which-key = {
        enable = true;
        settings = {
          win = {
            col = -1;
            width.max = 55;
            padding = [
              0
              1
            ];
          };
          plugins.presets.z = true;
        };
      };

      snacks = {
        enable = true;
        settings = {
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
        };
      };

      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          bash
          c
          cpp
          json
          lua
          markdown
          markdown_inline
          nix
          python
          rust
          toml
          vim
          yaml
        ];
      };

      render-markdown.enable = true;

      nvim-autopairs.enable = true;
      mini-surround.enable = true;
      comment.enable = true;

      conform-nvim = {
        enable = true;
        settings = {
          format_on_save = {
            timeout_ms = 3000;
            lsp_format = "fallback";
          };
          formatters_by_ft = {
            c = [ "clang_format" ];
            cpp = [ "clang_format" ];
            lua = [ "stylua" ];
            rust = [ "rustfmt" ];
            nix = [ "nixfmt" ]; # nixfmt-rfc-style provides the nixfmt executable.
          };
        };
      };
    };
  };
}
