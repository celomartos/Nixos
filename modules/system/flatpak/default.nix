{ ... }:

{
  services.flatpak = {
    enable = true;
    packages = [
      "com.heroicgameslauncher.hgl"
      "com.interversehq.qView"
      "com.obsproject.Studio"
      "com.obsproject.Studio.Plugin.OBSVkCapture"
      "com.obsproject.Studio.Plugin.PipeWireAudioCapture"
      "com.stremio.Stremio"
      "com.usebottles.bottles"
      "it.mijorus.gearlever"
      "md.obsidian.Obsidian"
      "net.davidotek.pupgui2"
      "org.gimp.GIMP"
      "io.mpv.Mpv"
      "org.prismlauncher.PrismLauncher"
      "org.qbittorrent.qBittorrent"
    ];
    update.auto = {
      enable = true;
      onCalendar = "daily";
    };
  };
}
