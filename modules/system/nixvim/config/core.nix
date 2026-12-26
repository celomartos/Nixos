{
  config,
  lib,
  pkgs,
  vimMonotonic,
  vimMonochrome,
  ...
}:

let
  monotonic = pkgs.vimUtils.buildVimPlugin {
    pname = "vim-monotonic";
    version = "0-unstable-2019-07-26";
    src = vimMonotonic;
  };

  monochrome = pkgs.vimUtils.buildVimPlugin {
    pname = "monochrome-nvim";
    version = "0-unstable-2021-07-14";
    src = vimMonochrome;
  };
in
{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      nixpkgs.source = pkgs.path;

      # All three monochrome themes are installed; Quiet remains the startup default.
      extraPlugins = [
        pkgs.vimPlugins.lackluster-nvim
        monotonic
        monochrome
      ];
      colorscheme = "monochrome";

      globals.mapleader = " ";

      opts = {
        termguicolors = true;
        clipboard = "unnamedplus";
        confirm = true;
        autoread = true;
        number = true;
        relativenumber = false;
        autoindent = true;
        smartindent = true;
        expandtab = true;
        shiftwidth = 2;
        tabstop = 2;
        shiftround = true;
        undofile = true;
      };
    };
  };
}
