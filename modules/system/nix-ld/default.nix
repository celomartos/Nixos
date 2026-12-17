{ pkgs, lib, ... }:

let
  gstreamerPackages = with pkgs.gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
  ];
in
{
  programs.nix-ld = {
    enable = true;
    libraries =
      with pkgs;
      [
        glib
        gobject-introspection
        nspr
        nss
        atk
        at-spi2-atk
        cups
        dbus
        cairo
        gtk3
        pango
        libX11
        libXcomposite
        libXdamage
        libXext
        libXfixes
        libXrandr
        libgbm
        expat
        libxcb
        libxkbcommon
        systemd
        alsa-lib
        libglvnd
        wayland
        stdenv.cc.cc.lib
        libpulseaudio
      ]
      ++ gstreamerPackages;
  };

  environment.variables = {
    GST_PLUGIN_SYSTEM_PATH_1_0 = lib.makeSearchPath "lib/gstreamer-1.0" (
      map lib.getLib gstreamerPackages
    );
  };

}
