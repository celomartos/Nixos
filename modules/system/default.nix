{ lib, ... }:

let
  entries = builtins.readDir ./.;
  rootModules = lib.filterAttrs
    (name: type: type == "regular" && lib.hasSuffix ".nix" name && name != "default.nix")
    entries;
  moduleDirectories = lib.filterAttrs
    (name: type: type == "directory" && builtins.pathExists (./${name}/default.nix))
    entries;
in
{
  imports =
    lib.mapAttrsToList (name: _: ./. + "/${name}") rootModules
    ++ lib.mapAttrsToList (name: _: ./${name}/default.nix) moduleDirectories;
}
