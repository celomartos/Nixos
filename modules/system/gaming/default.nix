{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    protontricks.enable = true;
  };
  programs.gamescope = {
    enable = true;
    capSysNice = false;
  };

  environment.sessionVariables = {
    MESA_SHADER_CACHE_MAX_SIZE = "12G";

    # AMD_VULKAN_ICD = "RADV";
    # KWIN_COMPOSE = "O2ES";

    GSK_RENDERER = "gl";
  };

  environment.systemPackages = with pkgs; [
    prismlauncher
    mangohud
    wineWow64Packages.stable
    winetricks
    hydralauncher
    protonup-qt
    heroic
    mcaselector
  ];
}
