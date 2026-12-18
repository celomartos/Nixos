{ pkgs, ... }:

{
  services.gvfs.enable = true;
  environment.pathsToLink = [ "/share/thumbnailers" ];

  environment.systemPackages = with pkgs; [
    gdk-pixbuf
    libgsf
    poppler
    webp-pixbuf-loader
    unzip
    unrar
    zip
    p7zip
    woeusb
    nautilus
    file-roller
    file
  ];
}
