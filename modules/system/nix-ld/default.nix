{ pkgs, ... }:

{
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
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
      libxkbcommon
      stdenv.cc.cc.lib
      libpulseaudio
    ];
  };
}
