# NixOS Configuration

Declarative NixOS configuration managed with Flakes and organized into modular components.

The current configuration targets `x86_64-linux`, with a single host output named `nixos`.

## Deployment

From the repository root, test the configuration before activating it:

```sh
sudo nixos-rebuild test --impure --flake .#nixos
```

To build and activate the configuration permanently:

```sh
sudo nixos-rebuild switch --impure --flake .#nixos
```

The `--impure` flag is required because the host imports its hardware configuration from `/etc/nixos/hardware-configuration.nix`, which is stored outside this repository.

Review the changes in `flake.lock` before rebuilding, especially when updating major dependencies such as Nixpkgs, Lanzaboote or Chaotic Nyx.

## Repository Structure

- `flake.nix`: Defines the Flake inputs, binary caches and the `nixos` system configuration.
- `flake.lock`: Pins external dependencies to specific revisions.
- `hosts/nixos/`: Host-specific configuration, user settings and hardware configuration import.
- `modules/system/`: System modules organized by functionality and automatically imported.
- `modules/system/nixvim/config/`: Neovim configuration managed through Nixvim, including LSP, debugging, plugins, keymaps and runtime settings.

### Module Discovery

System modules are automatically discovered through `modules/system/default.nix`.

The import mechanism follows two rules:

- Root-level `.nix` files are imported automatically, except for `default.nix`.
- Subdirectories are imported only when they contain their own `default.nix`.

Additional files inside a module directory must therefore be explicitly imported by that directory's `default.nix`.

### Host Settings

Host-specific options are configured in `hosts/nixos/configuration.nix`.

The `userSettings` options control optional user-level configurations. The current host enables:

- Appearance
- Fastfetch
- Nixvim
- Terminal

This keeps optional user configurations separate from the system modules that are always imported.

## Main Components

- **Desktop environments:** Hyprland and GNOME, with GDM as the display manager.
- **Hyprland environment:** Waybar, Rofi, Mako, clipboard management and custom Lua configuration generated declaratively through Nix.
- **Boot and security:** Secure Boot through Lanzaboote and sbctl, using the CachyOS kernel.
- **Gaming:** Steam, Heroic, Gamescope and Protontricks.
- **Software management:** Flatpak through `nix-flatpak`, with automatic daily updates.
- **System services:** PipeWire, NetworkManager, DNS proxy and customized systemd service hardening.
- **Development:** Nixvim, Git, C/C++, Rust, Python and Lua tooling.

## Machine-Specific Requirements

This configuration relies on a few files and resources that are intentionally kept outside the repository.

### Hardware Configuration

The host imports:

```text
/etc/nixos/hardware-configuration.nix
```

This file is generated locally by NixOS and contains machine-specific information, such as filesystems, swap devices and hardware-related settings.

It must exist on the target machine before rebuilding the configuration.

### Secure Boot Keys

Lanzaboote uses the local sbctl key bundle:

```text
/var/lib/sbctl
```

The signing keys are machine-specific and must be enrolled and available locally. Private keys should never be committed to this repository.

## Important Configuration Notes

### Kernel Security

The boot configuration currently includes:

```nix
"mitigations=off"
```

This disables CPU vulnerability mitigations in exchange for potential performance benefits. It is a deliberate security trade-off, not a generally recommended setting.

Review this parameter before deploying the configuration on another machine.

### NixOS State Version

The `system.stateVersion` option is defined in:

```text
hosts/nixos/configuration.nix
```

Its current value is `26.05`.

Do not change this value during ordinary system upgrades. It represents the compatibility baseline for stateful NixOS defaults, not the currently installed NixOS version.
