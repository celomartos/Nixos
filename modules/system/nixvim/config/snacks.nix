{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim.plugins.snacks = {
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
  };
}
