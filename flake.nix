{
  description = "NixOS configuration for celin";

  # ============================================================================
  # FLAKE SETTINGS
  # ============================================================================

  # Binary caches used when operating through this flake.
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
    # Package channels used by the system.
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    # Neovim configuration module.
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Monochrome Vim colorscheme (pinned to its latest upstream commit).
    vimMonotonic = {
      url = "github:treycucco/vim-monotonic/971639d53641aa60cc2da81ffa790a8aab443d2c";
      flake = false;
    };

    # Monochrome Neovim colorscheme.
    vimMonochrome = {
      url = "github:kdheepak/monochrome.nvim/2de78d9688ea4a177bcd9be554ab9192337d35ff";
      flake = false;
    };

    # Additional NixOS modules.
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
    };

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
      # Main NixOS system configuration.
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        # Make the pinned colorscheme sources available to NixOS modules.
        specialArgs = {
          inherit vimMonotonic vimMonochrome;
        };

        # Compose the system and external modules.
        modules = [
          ./hosts/nixos

          # Nixvim is configured as a NixOS module and installed system-wide.
          nixvim.nixosModules.nixvim

          # External modules
          nix-flatpak.nixosModules.nix-flatpak
          lanzaboote.nixosModules.lanzaboote
          chaotic.nixosModules.default
        ];
      };
    };
}
