{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    easyeffects
    ffmpeg
    playerctl
  ];
}
