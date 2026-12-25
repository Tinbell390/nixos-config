# nixos-config

Tinbell's NixOS configuration (hostname `WindArc`; the flake
configuration is still named `nixos`, so rebuilds use `.#nixos`).
It boots from a 256GB external SSD on multiple PCs, so the config
stays hardware-portable. Desktop: niri + Noctalia (shell and
greeter), ported from the iwami Ubuntu testbed. Browser: Brave.
Terminal: Alacritty. File manager: Thunar.

## Layout

- `flake.nix` — inputs (nixpkgs unstable, Home Manager, Noctalia) and
  the `nixos` system configuration
- `configuration.nix` — system configuration (imports
  `hardware-configuration.nix`, which is machine-local and not in git)
- `modules/desktop.nix` — system-level desktop: niri as the default
  session, Noctalia greeter, polkit, fonts, Thunar services, DDC/CI
  brightness (ddcutil + i2c group)
- `modules/portable-hardware.nix` — broad initrd modules and firmware
  so the same SSD boots on different PCs
- `modules/virtualisation.nix` — libvirt/QEMU/KVM and the declarative
  NixVirt definitions in `config/vm/` (Windows VM, default NAT
  network; unlisted domains/networks are deleted from libvirt).
  Libvirt secret encryption is disabled because a TPM-sealed key
  would not open on another PC
- `home/tinbell.nix` — Home Manager: Noctalia, packages, dotfiles
- `config/` — raw dotfiles linked into `~/.config/` as plain text
  (niri, Noctalia palette/config, Alacritty, tmux, Thunar, ...)
- `assets/` — images referenced by the desktop config
  (`icom.webp` / `icom-dark.webp` session icons,
  `wallpaper_light_thema.jpg` / `wallpaper_dark_thema.jpg`)
- `karukan.nix` — karukan IME package

## Usage

Flakes only see git-tracked files, so the machine-local hardware
config has to be intent-to-added before every rebuild (a `git pull`
can drop the intent-to-add; re-run it if the build complains that
`hardware-configuration.nix` is not tracked):

```sh
cd /etc/nixos
# first time only: generate the machine-local hardware config
sudo nixos-generate-config --show-hardware-config > hardware-configuration.nix

git pull
git add assets/            # keep the images tracked for the flake
git add -f -N hardware-configuration.nix
sudo nixos-rebuild switch --flake .#nixos
```

After a successful rebuild, commit `flake.lock` and any new files in
`assets/` so the next machine builds the same system. Never commit
`hardware-configuration.nix`.

## Theme

NeonMintLime palette — light white × `#00FFD5`, dark black ×
`#9DFF00`. Noctalia switches light/dark automatically at sunrise and
sunset (coordinates in `config/noctalia/config.toml`); the wallpaper
and the session icon follow the mode via hooks. Alacritty, GTK
(Thunar) and niri colors follow through Noctalia app templates.

## 日常の更新手順

```sh
cd /etc/nixos
git pull
# pullでintent-to-addが外れることがあるため、毎回実行する
git add -f -N hardware-configuration.nix
sudo nixos-rebuild switch --flake .#nixos
```

ビルドだけ確認したい場合は `switch` の代わりに `build` を使う。

## ハードウェア構成が変わったとき（別PCで起動した場合など）

```sh
cd /etc/nixos
sudo nixos-generate-config --show-hardware-config > hardware-configuration.nix
git add -f -N hardware-configuration.nix
sudo nixos-rebuild switch --flake .#nixos
```

`hardware-configuration.nix` はマシン固有なのでgitにはコミットしない（`.gitignore` 済み）。
ファイルシステムのUUIDは外付けSSD側のものなのでPCが変わっても不変。
カーネルモジュールまわりは `modules/portable-hardware.nix` で広めに確保している。

## 新しいPCで初めてセットアップするとき

```sh
sudo git clone https://github.com/Tinbell390/nixos-config.git /etc/nixos
cd /etc/nixos
sudo nixos-generate-config --show-hardware-config > hardware-configuration.nix
git add -f -N hardware-configuration.nix
sudo nixos-rebuild switch --flake .#nixos
```

`assets/` 配下の画像（壁紙・アイコン）がリポジトリに無い場合は、
配置して `git add assets/` してからビルドする。

## Einklang (REGZA PC D714/T7KW)

Second host for browser + office use: `nixos-rebuild switch --flake .#Einklang`.
Its `hosts/einklang/hardware-configuration.nix` is machine-local but must be
tracked (committed locally or at least staged) for flakes to see it; only the
root `/hardware-configuration.nix` (WindArc) is gitignored.

## ErvaTronc (headless compute helper)

1. Generate hardware config into the host directory:
   `nixos-generate-config --show-hardware-config > hosts/ervatronc/hardware-configuration.nix`
2. `git add -N hosts/ervatronc/hardware-configuration.nix` (flakes only see tracked files)
3. Build: `sudo nixos-rebuild switch --flake .#ErvaTronc`
4. Set passwords at install time (root, then `passwd tinbell` on console);
   remote access is the muse account by key, SSH limited to iwami.

Access (standard procedure, verified 2026-12-25):

- ErvaTronc sits on the isolated segment 192.168.50.2/24, reachable only
  from iwami (192.168.50.1). It is never exposed outside that segment.
- The `muse` account (docker group, no password) accepts Muse's key;
  `tinbell` accepts iwami's naito key. SSH is key-only and the firewall
  accepts port 22 only from 192.168.50.1.
- From Muse's VM, use `~/workspace/nixos-config-tools/ssh-ervatronc.sh
  [command...]`: it SSHes to iwami over Tailscale with agent forwarding,
  then to muse@192.168.50.2. Without agent forwarding the second hop is
  refused, because iwami's muse account holds no key for ErvaTronc.
- Wake procedure on iwami: activate the `ervatronc` NetworkManager
  profile, enable NAT for 192.168.50.0/24 via Wi-Fi, send the WoL magic
  packet to a4:bb:6d:94:08:8e, then wait for SSH. Script:
  `~/workspace/nixos-config-tools/wake-ervatronc.sh` (run on iwami, sudo).
- Rebuild after pulling this repo on ErvaTronc:
  `git pull && git add -f -N hosts/ervatronc/hardware-configuration.nix`
  (if the intent-to-add was dropped), then
  `sudo nixos-rebuild switch --flake .#ErvaTronc`.
