{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.userSettings.xdg;
  imageMimeTypes = [
    "image/jpeg"
    "image/jpg"
    "image/png"
    "image/gif"
    "image/webp"
    "image/bmp"
    "image/tiff"
    "image/svg+xml"
    "image/avif"
    "image/avif-sequence"
    "image/heic"
    "image/heif"
    "image/apng"
    "image/jxl"
    "image/vnd.adobe.photoshop"
    "image/x-xcf"
    "image/openraster"
    "application/psd"
    "application/photoshop"
    "application/x-krita"
    "image/icns"
    "image/x-icon"
    "image/x-tga"
    "image/x-pcx"
    "image/x-portable-bitmap"
    "image/x-portable-graymap"
    "image/x-portable-pixmap"
    "image/x-portable-anymap"
    "image/x-exr"
    "image/x-rgb"
    "image/x-sgi"
    "image/x-sgi-bw"
    "image/x-sgi-rgba"
    "image/x-sun-raster"
    "image/vnd.radiance"
    "image/vnd.wap.wbmp"
  ];

  desktopItems = with pkgs; [
    (makeDesktopItem {
      name = "neovim";
      desktopName = "Neovim";
      genericName = "Text Editor";
      exec = "kitty nvim %F";
      terminal = false;
      noDisplay = true;
      categories = [
        "Utility"
        "TextEditor"
        "Development"
      ];
      mimeTypes = [
        "text/plain"
        "text/x-c"
        "text/x-c++"
        "text/x-python"
        "text/x-java"
        "text/x-shellscript"
        "text/x-makefile"
        "application/json"
        "application/xml"
      ];
    })
    (makeDesktopItem {
      name = "qview";
      desktopName = "qView";
      genericName = "Image Viewer";
      exec = "qview %F";
      terminal = false;
      noDisplay = false;
      categories = [
        "Graphics"
        "Viewer"
      ];
      mimeTypes = imageMimeTypes;
    })
    (makeDesktopItem {
      name = "kitty";
      desktopName = "Kitty";
      genericName = "Terminal Emulator";
      exec = "kitty";
      noDisplay = false;
      terminal = false;
      categories = [
        "System"
        "TerminalEmulator"
      ];
    })
    (makeDesktopItem {
      name = "com.stremio.Stremio";
      desktopName = "Stremio";
      comment = "Freedom To Stream";
      icon = "com.stremio.Stremio";
      categories = [
        "Utility"
        "AudioVideo"
        "Video"
        "Player"
      ];
      exec = "flatpak run --branch=stable --arch=x86_64 --command=stremio com.stremio.Stremio --no-window-decorations";
      terminal = false;
      startupNotify = true;
      dbusActivatable = false;
      mimeTypes = [ "x-scheme-handler/stremio" ];
    })
  ];
in
{
  options.userSettings.xdg.enable = lib.mkEnableOption "XDG user configuration";

  config = lib.mkIf cfg.enable {
    xdg.mime.defaultApplications = (lib.genAttrs imageMimeTypes (_: "qview.desktop")) // {
      "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
      "text/plain" = [ "neovim.desktop" ];
      "text/x-c" = [ "neovim.desktop" ];
      "text/x-c++" = [ "neovim.desktop" ];
      "text/x-python" = [ "neovim.desktop" ];
      "text/x-java" = [ "neovim.desktop" ];
      "text/x-shellscript" = [ "neovim.desktop" ];
      "text/x-makefile" = [ "neovim.desktop" ];
      "application/json" = [ "neovim.desktop" ];
      "application/xml" = [ "neovim.desktop" ];
      "application/zip" = "org.gnome.FileRoller.desktop";
      "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
      "application/x-rar" = "org.gnome.FileRoller.desktop";
      "application/x-tar" = "org.gnome.FileRoller.desktop";
      "application/gzip" = "org.gnome.FileRoller.desktop";
      "application/x-bzip2" = "org.gnome.FileRoller.desktop";
      "application/x-xz" = "org.gnome.FileRoller.desktop";
    };

    environment.systemPackages = desktopItems;
  };
}
