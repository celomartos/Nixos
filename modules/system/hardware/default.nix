{ pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.cpu.amd.ryzen-smu.enable = true;
  powerManagement.cpuFreqGovernor = "performance";
  environment.sessionVariables.MESA_SHADER_CACHE_MAX_SIZE = "12G";
  hardware.amdgpu.overdrive.enable = true;
  services.lact.enable = true;
  services.snapper = {
    snapshotInterval = "weekly";
    persistentTimer = true;
    cleanupInterval = "1d";
    configs.home = {
      SUBVOLUME = "/home";
      FSTYPE = "btrfs";
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_LIMIT_HOURLY = 0;
      TIMELINE_LIMIT_DAILY = 0;
      TIMELINE_LIMIT_WEEKLY = 2;
      TIMELINE_LIMIT_MONTHLY = 0;
      TIMELINE_LIMIT_YEARLY = 0;
    };
  };
  zramSwap = {
    enable = true;
    algorithm = "lz4";
    memoryPercent = 100;
    priority = 100;
  };
  services.fstrim.enable = true;

  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
  '';

  environment.systemPackages = with pkgs; [
    lm_sensors
    compsize
    btrfs-assistant
    ntfs3g
    vulkan-tools
    mesa-demos
    geekbench
    stress-ng
    cpu-x
    dmidecode
  ];
}
