{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim = {
      # ============================================================================
      # THEME
      # ============================================================================

      colorscheme = "oxocarbon";
      extraPlugins = [
        pkgs.vimPlugins.oxocarbon-nvim
        pkgs.vimPlugins.nvim-nio
        pkgs.vimPlugins.catppuccin-nvim
        pkgs.vimPlugins.tokyonight-nvim
        pkgs.vimPlugins.kanagawa-nvim
        pkgs.vimPlugins.gruvbox-nvim
        pkgs.vimPlugins.vim-moonfly-colors
      ];

    };
  };
}
