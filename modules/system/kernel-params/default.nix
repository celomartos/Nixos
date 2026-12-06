{ ... }:

{
  boot.kernelParams = [
    "quiet"
    "rd.udev.log_level=3"
    "rd.systemd.show_status=auto"
    "amd_pstate=active"
    "preempt=full"
    "transparent_hugepage=madvise"
  ];

  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "vm.swappiness" = 150;
    "vm.page-cluster" = 1;
    "kernel.nmi_watchdog" = 0;
    "net.core.netdev_max_backlog" = 4096;
    "vm.vfs_cache_pressure" = 100;
  };
}
