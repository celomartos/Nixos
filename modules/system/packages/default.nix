{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    bat
    btop
    wget
    jq
    tree
    file
    pciutils
    psmisc
    obsidian
    gimp
  ];
}
