{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.userSettings.browser;
  userHome = config.users.users.celin.home;
  extensionIds = [
    "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
    "ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
    "jcokkipkhhgiakinbnnplhkdbjbgcgpe" # uBlock Origin
  ];
  extensionManifests = map (id: {
    inherit id;
    source = config.environment.etc."brave-origin/extensions/${id}.json".source;
  }) extensionIds;
in
{
  options.userSettings.browser.enable = lib.mkEnableOption "user browser preferences";

  config = lib.mkMerge [
    { environment.systemPackages = [ pkgs.brave-origin ]; }
    (lib.mkIf cfg.enable {
      # Match Home Manager's per-user external extension manifests so Brave
      # keeps control of the extensions instead of locking them as policies.
      environment.etc = lib.genAttrs (map (id: "brave-origin/extensions/${id}.json") extensionIds) (_: {
        text = builtins.toJSON {
          external_update_url = "https://clients2.google.com/service/update2/crx";
        };
      });

      system.activationScripts.braveOriginExtensions = lib.stringAfter [ "users" ] ''
        brave_extensions_dir="${userHome}/.config/BraveSoftware/Brave-Origin/External Extensions"
        install -d -o celin -g users -m 755 "$brave_extensions_dir"
        ${lib.concatMapStringsSep "\n" (manifest: ''
          ln -sfn "${manifest.source}" "$brave_extensions_dir/${manifest.id}.json"
          chown -h celin:users "$brave_extensions_dir/${manifest.id}.json"
        '') extensionManifests}
      '';
    })
  ];
}
