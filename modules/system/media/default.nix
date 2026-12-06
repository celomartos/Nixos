{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    easyeffects
    mpv
    ffmpeg
    playerctl
    obs-studio
    obs-studio-plugins.obs-pipewire-audio-capture
    obs-studio-plugins.obs-scene-as-transition
    obs-studio-plugins.obs-vkcapture
  ];
}
