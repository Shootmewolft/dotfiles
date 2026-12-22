<div align="center">

# dotfiles

**My Arch Linux and Hyprland setup, one folder per app.**

A dark, quiet desktop built around the keyboard: tiling windows, a terminal-first workflow<br>
and a single colour palette shared by every tool.

![Arch Linux](https://img.shields.io/badge/Arch_Linux-0E0E0E?style=flat-square&logo=archlinux&logoColor=7FB4CA)
![Hyprland](https://img.shields.io/badge/Hyprland-0E0E0E?style=flat-square&logo=hyprland&logoColor=7FB4CA)
![Neovim](https://img.shields.io/badge/Neovim-0E0E0E?style=flat-square&logo=neovim&logoColor=7FB4CA)
![Ghostty](https://img.shields.io/badge/Ghostty-0E0E0E?style=flat-square&logo=ghostty&logoColor=7FB4CA)
![Zsh](https://img.shields.io/badge/Zsh-0E0E0E?style=flat-square&logo=zsh&logoColor=7FB4CA)

[What is inside](#what-is-inside) ·
[Palette](#palette) ·
[Install](#install) ·
[Conventions](#conventions)

</div>

## What is inside

**Desktop**

| Folder | What it configures |
|---|---|
| [`hypr`](hypr) | Hyprland in Lua: keybinds, window rules, monitors, idle and lock screen |
| [`quickshell`](quickshell) | Bar, launcher, sidebars and overlays |
| [`desktop-shell`](desktop-shell) | Settings for the desktop shell |
| [`matugen`](matugen) | Templates that push the palette into every themed app |
| [`sddm`](sddm) | Login screen |
| [`gtk-3.0`](gtk-3.0) · [`gtk-4.0`](gtk-4.0) · [`fontconfig`](fontconfig) | Toolkit theme and font rendering |
| [`xdg-desktop-portal`](xdg-desktop-portal) | Portals for screen sharing and file pickers |

**Terminal**

| Folder | What it configures |
|---|---|
| [`ghostty`](ghostty) · [`kitty`](kitty) | Terminal emulators, with themes and shaders |
| [`zsh`](zsh) · [`starship`](starship) | Shell and prompt |
| [`zellij`](zellij) · [`herdr`](herdr) · [`herdr-auto-title`](herdr-auto-title) | Multiplexers: layouts, plugins and themes |
| [`lf`](lf) · [`eza`](eza) · [`bat`](bat) · [`btop`](btop) | File manager, listing, paging and monitoring |
| [`git`](git) · [`lazygit`](lazygit) | Git defaults and TUI |

**Editors and tools**

| Folder | What it configures |
|---|---|
| [`nvim`](nvim) | Neovim on LazyVim, with my plugin overrides |
| [`zed`](zed) · [`vscode`](vscode) · [`nano`](nano) | Settings, keymaps and tasks |
| [`opencode`](opencode) · [`pi`](pi) | AI coding agents: config, themes and skills |
| [`obsidian`](obsidian) | Vault theme snippet |
| [`sqlit`](sqlit) | Database TUI theme |

**System**

| Folder | What it configures |
|---|---|
| [`makepkg`](makepkg) · [`yay`](yay) | Faster AUR builds |
| [`chromium-flags`](chromium-flags) | Wayland flags for Chromium-based browsers and Electron apps |

## Palette

[Kanagawa Wave](https://github.com/rebelot/kanagawa.nvim) accents on a neutral, near-black background.

| | Role | Hex |
|---|---|---|
| ![](https://img.shields.io/badge/-%20-0E0E0E?style=flat-square) | Background | `#0E0E0E` |
| ![](https://img.shields.io/badge/-%20-DCD7BA?style=flat-square) | Foreground | `#DCD7BA` |
| ![](https://img.shields.io/badge/-%20-7FB4CA?style=flat-square) | Accent | `#7FB4CA` |
| ![](https://img.shields.io/badge/-%20-223249?style=flat-square) | Selection | `#223249` |

Font: **IosevkaTerm Nerd Font**.

## Install

On a fresh Arch install, with a normal user that can use `sudo`:

```bash
sudo pacman -S --needed git
git clone https://github.com/Shootmewolft/dotfiles.git ~/dev/config/dotfiles
cd ~/dev/config/dotfiles

./install.sh --dry-run   # print every change without making it
./install.sh             # desktop only
./install.sh --apps      # desktop plus my personal apps
```

It installs the packages, links the configs, and sets up fonts, zsh, the login screen and system services. It is safe to run again. Anything it replaces in your home directory is moved to `~/.local/state/dotfiles-backup`.

| Edit this | To change |
|---|---|
| [`install/packages`](install/packages) | Packages, split into desktop and personal apps |
| [`install/links.txt`](install/links.txt) | Which files are linked, and where |
| [`install/etc`](install/etc) | System settings copied to `/etc` |

To take a single app instead, link its folder by hand:

```bash
ln -s "$PWD/nvim" ~/.config/nvim
```

> [!WARNING]
> These files are tuned for my machine. Set your screens in `hypr/monitors.lua`, and install the GPU driver and CPU microcode yourself. If your user is not `shoot`, the installer lists the files with paths to change.

## Conventions

- **One folder per app**, named after the app.
- **The repo is the source of truth.** Live configs are symlinks into it, so every change shows up in `git status`.
- **No secrets.** Files that hold tokens, passwords or personal data stay local and are never tracked.
- **Notes live next to the config.** A folder with a non-obvious decision has its own `README.md`.

---

<div align="center">

Maintained by [**Alvaro Pedrozo**](https://github.com/Shootmewolft)

</div>
