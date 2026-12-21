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

  gstPluginPath = lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gstreamerPackages;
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

  environment.sessionVariables = {
    GST_PLUGIN_SYSTEM_PATH_1_0 = gstPluginPath;

    GST_PLUGIN_SCANNER = "${pkgs.gst_all_1.gstreamer}/libexec/gstreamer-1.0/gst-plugin-scanner";
  };
}
