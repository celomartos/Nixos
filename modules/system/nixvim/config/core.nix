{
  config,
  lib,
  pkgs,
  vimMonotonic,
  ...
}:

let
  monotonic = pkgs.vimUtils.buildVimPlugin {
    pname = "vim-monotonic";
    version = "0-unstable-2019-07-26";
    src = vimMonotonic;
  };
in
{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      nixpkgs.source = pkgs.path;

      # Both monochrome themes are installed; Monotonic is the startup default.
      extraPlugins = [
        pkgs.vimPlugins.lackluster-nvim
        monotonic
      ];
      colorscheme = "monotonic";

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
