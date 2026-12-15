{ ... }:
{
  users.users.celin = {
    isNormalUser = true;
    createHome = true;
    description = "celin";
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "libvirtd"
    ];
  };

  userSettings = {
    appearance.enable = true;
    browser.enable = true;
    fastfetch.enable = true;
    nixvim.enable = true;
    fish.enable = true;
    terminal.enable = true;
  };

  system.stateVersion = "26.05";
}
