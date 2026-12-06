{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.userSettings.fastfetch;
in
{
  options.userSettings.fastfetch.enable = lib.mkEnableOption "Fastfetch configuration";

  config = lib.mkMerge [
    { environment.systemPackages = [ pkgs.fastfetch ]; }
    (lib.mkIf cfg.enable {
      environment.etc."fastfetch/config.jsonc".text = ''
        {
          "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/master/doc/json_schema.json",
          "logo": { "type": "kitty", "height": 16, "padding": { "right": 4 } },
          "display": {
            "color": { "keys": "white", "output": "white" },
            "key": { "width": 13, "type": "both" }, "brightColor": false
          },
          "modules": [
            { "type": "break" }, { "type": "title", "format": "{user-name}@{host-name}" },
            { "type": "os", "key": "System  | ", "keyIcon": "", "format": "{name} {version}" },
            { "type": "kernel", "key": "Kernel  | ", "keyIcon": "" },
            { "type": "shell", "key": "Shell   | ", "keyIcon": "" },
            { "type": "packages", "key": "Pkgs    | ", "keyIcon": "" },
            { "type": "wm", "key": "WM      | ", "keyIcon": "" },
            { "type": "uptime", "key": "Uptime  | ", "keyIcon": "" },
            { "type": "custom", "format": "────────────────────────────" },
            { "type": "gpu", "key": "GPU     | ", "keyIcon": "" },
            { "type": "cpu", "key": "CPU     | ", "keyIcon": "" },
            { "type": "memory", "key": "Memory  | ", "keyIcon": "" },
            { "type": "swap", "key": "Swap    | ", "keyIcon": "" },
            { "type": "disk", "key": "Storage | ", "keyIcon": "", "folders": "/" }
          ]
        }
      '';
    })
  ];
}
