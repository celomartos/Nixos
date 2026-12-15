{ config, pkgs, ... }:

{
  programs.dux-shell = {
    enable = true;
    systemd = {
      enable = false;
    };
  };
  programs.dux-search = {
    enable = true;
    systemd = {
      enable = false;
      target = "default.target";
    };
  };
}
