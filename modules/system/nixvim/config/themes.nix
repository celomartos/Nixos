{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim = {
      colorscheme = "quiet";
    };
  };
}
