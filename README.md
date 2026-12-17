# nixos-config

Tinbell's NixOS configuration. Desktop: niri + Noctalia (ported from the
iwami Ubuntu testbed), with COSMIC kept as an alternative session.

## Layout

- `flake.nix` — inputs (nixpkgs unstable, Home Manager, Noctalia) and
  the `nixos` system configuration
- `configuration.nix` — system configuration (imports
  `hardware-configuration.nix`, which is machine-local and not in git)
- `modules/desktop.nix` — system-level desktop: niri, polkit, fonts,
  Thunar services
- `home/tinbell.nix` — Home Manager: Noctalia, packages, dotfiles
- `config/` — raw dotfiles linked into `~/.config/` as plain text
  (niri, Noctalia palette/config, Alacritty, rofi, tmux, ...)
- `assets/` — images referenced by the desktop config
- `karukan.nix` — karukan IME package

## Usage

```sh
# hardware-configuration.nix must exist locally (nixos-generate-config)
sudo nixos-rebuild switch --flake .#nixos
```

Theme: NeonMintLime palette — light white × `#00FFD5`,
dark black × `#9DFF00`.
