{ config, lib, ... }:

{
  options.userSettings.nixvim.enable = lib.mkEnableOption "Nixvim configuration";
  imports = [ ./config ];
}
