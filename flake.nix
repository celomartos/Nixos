{
  description = "NixOS configuration for celin";

  # ============================================================================
  # FLAKE SETTINGS
  # ============================================================================

  nixConfig = {
    extra-substituters = [
      "https://nixpkgs.cachix.org"
      "https://hyprland.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nixpkgs.cachix.org-1:q91R6hxbwFvDqTSDKwDAV4T5PxqXGxswD8vhONFMeOE="
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
    ];
  };

  # ============================================================================
  # FLAKE INPUTS
  # ============================================================================

  inputs = {
    # Stable package channel.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Neovim configuration.
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Monochrome Vim colorscheme.
    vimMonotonic = {
      url = "github:treycucco/vim-monotonic/971639d53641aa60cc2da81ffa790a8aab443d2c";
      flake = false;
    };

    # Monochrome Neovim colorscheme.
    vimMonochrome = {
      url = "github:kdheepak/monochrome.nvim/2de78d9688ea4a177bcd9be554ab9192337d35ff";
      flake = false;
    };

    # Chaotic Nyx packages and overlay.
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    # Secure Boot.
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Flatpak management.
    nix-flatpak.url = "github:gmodena/nix-flatpak";
  };

  # ============================================================================
  # FLAKE OUTPUTS
  # ============================================================================

  outputs =
    {
      self,
      nixpkgs,
      nixvim,
      nix-flatpak,
      lanzaboote,
      chaotic,
      vimMonotonic,
      vimMonochrome,
      ...
    }:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = {
          inherit vimMonotonic vimMonochrome;
        };

        modules = [
          ./hosts/nixos

          # Nixvim.
          nixvim.nixosModules.nixvim

          # External modules.
          nix-flatpak.nixosModules.nix-flatpak
          lanzaboote.nixosModules.lanzaboote

          # Chaotic Nyx (NixOS Stable).
          chaotic.nixosModules.nyx-cache
          chaotic.nixosModules.nyx-overlay
          chaotic.nixosModules.nyx-registry
        ];
      };
    };
}
