{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    # Integrated terminal.
    programs.nixvim.plugins = {
      toggleterm = {
        enable = true;
        callSetup = false;
      };
    };
  };
}
