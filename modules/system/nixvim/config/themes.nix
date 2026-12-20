{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim = {
      colorscheme = "oxocarbon";
      extraPlugins = [
        pkgs.vimPlugins.oxocarbon-nvim
      ];
    };
  };
}
