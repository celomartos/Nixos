{ pkgs, ... }:

{
  services.flatpak = {
    enable = true;
    packages = [
      "com.discordapp.Discord"
      "com.heroicgameslauncher.hgl"
      "com.interversehq.qView"
      "com.obsproject.Studio"
      "com.obsproject.Studio.Plugin.OBSVkCapture"
      "com.obsproject.Studio.Plugin.PipeWireAudioCapture"
      "com.protonvpn.www"
      "com.stremio.Stremio"
      "com.usebottles.bottles"
      "it.mijorus.gearlever"
      "md.obsidian.Obsidian"
      "net.davidotek.pupgui2"
      "org.gimp.GIMP"
      "org.gnome.FileRoller"
      "io.mpv.Mpv"
      "org.kde.ark"
      "org.prismlauncher.PrismLauncher"
      "org.qbittorrent.qBittorrent"
      "org.vinegarhq.Sober"
    ];
    update.auto = {
      enable = true;
      onCalendar = "daily";
    };
  };

  systemd.user.services.bottles-graphite-css =
    let
      bottlesGtkCss = pkgs.writeText "bottles-graphite-gtk.css" ''
        :root {
          --window-bg-color: #1B1B1B;
          --view-bg-color: #1B1B1B;
          --headerbar-bg-color: #1B1B1B;
          --sidebar-bg-color: #1B1B1B;
          --secondary-sidebar-bg-color: #1B1B1B;
          --card-bg-color: #1B1B1B;
          --dialog-bg-color: #1B1B1B;
          --popover-bg-color: #1B1B1B;
          --overview-bg-color: #1B1B1B;
          --thumbnail-bg-color: #1B1B1B;
        }
      '';
    in
    {
      description = "Aplicar cores Graphite ao Bottles";
      wantedBy = [ "default.target" ];
      path = [ pkgs.coreutils ];
      script = ''
        bottlesGtkCssTarget="$HOME/.var/app/com.usebottles.bottles/config/gtk-4.0/gtk.css"
        if [ ! -e "$bottlesGtkCssTarget" ]; then
          install -D -m 644 ${bottlesGtkCss} "$bottlesGtkCssTarget"
        fi
      '';
      serviceConfig.Type = "oneshot";
    };
}
