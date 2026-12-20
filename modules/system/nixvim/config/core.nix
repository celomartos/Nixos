{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      nixpkgs.source = pkgs.path;
      colorscheme = "quiet";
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
