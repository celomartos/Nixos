{ ... }:

{
  services.flatpak = {
    enable = true;
    packages = [
      #flathub packages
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
      "com.github.tchx84.Flatseal"
      "org.gnome.TextEditor"
      "org.gnome.Boxes"

      #flatpark packages
      {
        appId = "com.brave.Origin";
        origin = "flatpark";
      }

    ];

    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
      {
        name = "flatpark";
        location = "https://dl.flatpark.org/flatpark.flatpakrepo";
      }
    ];

    update.auto = {
      enable = true;
      onCalendar = "daily";
    };
  };
}
