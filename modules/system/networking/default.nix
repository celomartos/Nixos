{ pkgs, ... }:

{
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  services.dnsproxy = {
    enable = true;
    settings = {
      upstream = [ "https://sky.rethinkdns.com/1:IBqAAAAIEAAAgA==" ];
      bootstrap = [
        "9.9.9.9:53"
        "149.112.112.112:53"
      ];
      listen-addrs = [
        "127.0.0.1"
        "::1"
      ];
      listen-ports = [ 53 ];
    };
  };
  networking.nameservers = [
    "127.0.0.1"
    "::1"
  ];
  services.resolved.enable = false;
  environment.systemPackages = with pkgs; [
    proton-vpn
    qbittorrent
    dig
  ];
}
