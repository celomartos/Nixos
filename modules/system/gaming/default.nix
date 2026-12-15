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
  };

  environment.systemPackages = with pkgs; [
    mangohud
    hydralauncher
    mcaselector
  ];
}
