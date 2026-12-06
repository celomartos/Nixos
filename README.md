# NixOS de Celin

Configuração declarativa do NixOS para a máquina `nixos`, usando Flakes e módulos organizados por função.

## Uso

Na raiz deste diretório, aplique a configuração com:

```sh
sudo nixos-rebuild switch --flake .#nixos
```

Para atualizar as dependências fixadas no `flake.lock`:

```sh
nix flake update
```

## Organização

- `flake.nix` e `flake.lock`: entradas externas e saída da configuração `nixos` (`x86_64-linux`).
- `hosts/nixos/`: usuário, opções do host e importação do hardware local.
- `modules/system/`: módulos do sistema, importados automaticamente a partir dos arquivos `.nix` e diretórios com `default.nix`.
- `modules/system/nixvim/config/`: configuração do Neovim via Nixvim, incluindo LSP, depuração, plugins, atalhos e sessões.

As opções `userSettings` do host ativam configurações de aparência, navegador, Fastfetch, Nixvim, Fish, terminal e associações XDG.

## Componentes principais

- Hyprland com Dux Shell e Dux Greeter.
- Secure Boot via Lanzaboote e kernel CachyOS.
- PipeWire, NetworkManager com DNS Proxy, Flatpak, Steam e libvirt.
- Ferramentas de desenvolvimento, mídia, jogos e aplicativos desktop.

## Dependências locais

Cada máquina precisa do arquivo gerado de hardware em `/etc/nixos/hardware-configuration.nix`; ele fica fora deste diretório porque contém identificadores de disco e outras configurações locais. O Secure Boot também depende das chaves locais no bundle padrão do sbctl.

O `system.stateVersion` está definido em `hosts/nixos/configuration.nix`; mantenha esse valor ao atualizar o sistema, salvo quando estiver seguindo as instruções de migração do NixOS.
