{ ... }:

{
  imports = [
    /etc/nixos/hardware-configuration.nix
    ./configuration.nix
    ../../modules/system
  ];
}
