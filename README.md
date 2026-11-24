# ❄️ NixOS Config

*A self-indulgent configuration made with careful attention.*

## Table of Contents
- [Vision](#vision)
    - [Design](#design)
    - [Tree](#tree)
- [Install](#install)
    - [Needs](#needs)
    - [Steps](#steps)
- [Cheatsheet](#cheatsheet)
    - [Tips](#tips)
    - [Shortcuts](#shortcuts)
    - [Software](#software)

https://github.com/user-attachments/assets/d02b4a61-11b9-4687-b84d-002247ab717e

## Vision

Principles guide the repository, yet none is absolute. Each is meant to add value, not an end by itself.

- Pure Nix whenever possible.
- Upstream first, KISS second, else workarounds.
- Owner-centric docs and configuration.

### Design

[flake-parts](https://github.com/hercules-ci/flake-parts) extends the flake, [import-tree](https://github.com/denful/import-tree) sources the tree. Combined, their dendritic pattern allows everything to be freely moved below [modules](./modules).

Brazilian Portuguese is enforced on locale and keyboard. That is, some matters follow the developer's preferences.

Naming aims at meaning. The code is written for a clueless notawyvern coming across it six months later. To learn, read the comments in the files.

Workarounds can be for the lack of better solutions. October 2026, [webapps](./modules/homemgr/zenbrowser/webapps.nix) e.g. rely on the Zen's *webapps* profile for full uBlock Origin.

### Tree

```bash
.
├── flake.lock
├── flake.nix
├── LICENSE
├── modules
│   ├── core # a full desktop needs that
│   │   ├── audio.nix
│   │   ├── boot.nix
│   │   ├── locale.nix
│   │   ├── loginmanager.nix
│   │   ├── network.nix
│   │   ├── packagemanager.nix
│   │   ├── sopsnix.nix
│   │   ├── users.nix
│   │   └── vars.nix
│   ├── homemgr # a full desktop needs that
│   │   ├── apps
│   │   │   ├── artixgames.nix
│   │   │   ├── cliapps.nix
│   │   │   └── guiapps.nix
│   │   ├── homemgr.nix
│   │   ├── mangowm
│   │   │   ├── mango-core.nix
│   │   │   └── mangowm.nix
│   │   └── zenbrowser
│   │       ├── ublock-lists.nix
│   │       ├── webapps.nix
│   │       └── zenbrowser.nix
│   ├── hosts
│   │   └── nixos
│   │       ├── configuration.nix
│   │       ├── _disko.nix
│   │       └── hardware.nix
│   └── more # without these things would be different
│       ├── eyd.nix
│       ├── kmscon.nix
│       ├── stylix.nix
│       ├── treefmt.nix
│       └── zram.nix
├── README.md
└── secrets
    └── secrets.yaml
```

## Install

> [!CAUTION]
> These instructions are not general purpose but for the developer only. They can lead to a broken system and to data loss. 

### Needs

- Nix
- Internet
- Root
- Private age key
- UEFI setup mode
- x86_64

### Steps

1. Export the variables.

```bash
export NIX_CONFIG="experimental-features = nix-command flakes"
export DISK=/dev/your_disk
export SECRETS=/private/key/path
```

2. Install NixOS.

```bash
git clone https://github.com/notawyvern/nixos-config 

nix run github:nix-community/disko/v1.13.0 -- \
    --yes-wipe-all-disks \
    --argstr drive "$DISK" \
    --mode destroy,format,mount \
    "./nixos-config/modules/hosts/nixos/_disko.nix"

nixos-install --flake ./nixos-config#nixos \
    --no-root-password \
    --no-channel-copy

install -D -o root -g root -m 0600 \
    $SECRETS \
    /mnt/var/lib/sops-nix/key.txt

```

## Cheatsheet

### Tips

- `nixos-rebuild` is disabled. Use [nh](https://github.com/nix-community/nh), a modern alternative, instead.
- There is a BitWarden extension for Zen to log in.
- Waybar icons are minimal GUI settings. Press the brightness and audio keys if available.
- [flake.nix](./flake.nix) fetches a single wallpaper from [this repository](https://github.com/notawyvern/wallpapers). Source another image to replace it.
- Run `nix fmt` in the directory root to format the Nix code.
- [eyd](https://github.com/misuzu/eyd) will [*erase your darlings*](https://grahamc.com/blog/erase-your-darlings/). The three latest boots are under `/oldroot`.

### Shortcuts

The Windows or the Super key is used as Mod (modifier). The following shortcuts are the most important.

- **Arrow keys**: press during boot to select generations
- **Mod+B**: opens browser
- **Mod+W**: launches the tofi launcher
- **Mod+T**: opens the foot terminal
- **Mod+Q**: closes the currently focused window
- **Mod+number**: changes the workspace
- **Ctrl+Alt+Space**: quits mangowm back to Noctalia Greeter
- **Mod+Shift+U**: powers off
- **Mod+Shift+R**: reboots

### Software

- **Bootloader**: Limine
- **Wayland Compositor**: mangowm
- **Login Manager**: Noctalia Greeter
- **Browser**: Zen Browser

**Most programs follow:**

> [!NOTE]
> These are the installed ones as of the time of writing and can suddenly change.

* **IT**
    - VSCodium
    - git
    - foot as a terminal emulator
    - Vim
    - fish (with vi mode)

* **FUN**
    - OpenTubeX for YouTube
    - Artix Games (tofi + Artix Ruffle fork)

* **GENERAL**
    - mpc-qt
    - fastfetch
    - Zen Browser
    - PhotoCraft
    - mako
    - Qalculate! (Qt)
    - GVim
    - pcmanfm-qt
    - lxqt-archiver
    - qps
    - sioyek
    - imv for images

* **WEBAPPS**
    - Spotify
    - ChatGPT
    - Koofr
    - ProtonMail
