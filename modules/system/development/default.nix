{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    codex
    antigravity-cli
    git
    lazygit
    gdb
    cmake
    gnumake
    clang
    pnpm
    electron
    fd
    ripgrep
    fzf
    tree
    jq
    wget
    bat
    luaPackages.tree-sitter-cli
    android-tools
    (python3.withPackages (
      ps: with ps; [
        opencv4
        numpy
        pillow
        evdev
        pyinstaller
        pyqt5
      ]
    ))
    cargo
    lua
    rustc
    nixfmt
    rustfmt
    stylua
  ];
}
