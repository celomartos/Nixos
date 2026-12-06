{ pkgs, ... }:

{
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [ thunar-archive-plugin thunar-volman thunar-media-tags-plugin ];
  };
  services.gvfs.enable = true;
  services.tumbler.enable = true;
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
    file-roller
    kdePackages.ark
    qview
    woeusb
  ];
}
