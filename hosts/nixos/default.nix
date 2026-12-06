{ ... }:

{
  imports = [
    /etc/nixos/hardware-configuration.nix
    ./configuration.nix
    ../../modules/system
  ];

  # The system init lives under /nix/store. Mount the separate Btrfs /nix
  # subvolume in the initrd before systemd switches from /sysroot.
  fileSystems."/nix".neededForBoot = true;
}
