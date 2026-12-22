#!/usr/bin/env bash
set -euo pipefail

readonly DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly INSTALL_DIR="$DOTFILES/install"
readonly PACKAGES_DIR="$INSTALL_DIR/packages"
readonly LINKS_FILE="$INSTALL_DIR/links.txt"
readonly REQUIREMENTS_FILE="$INSTALL_DIR/python-requirements.txt"
readonly BACKUP_DIR="$HOME/.local/state/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

readonly VENV_DIR="$HOME/.local/state/quickshell/.venv"
readonly PYTHON_VERSION="3.12"
readonly FONTS_DIR="$HOME/.local/share/fonts"
readonly WALLPAPERS_DIR="$HOME/Pictures/Wallpapers"
readonly LOCAL_BIN_DIR="$HOME/.local/bin"
readonly SHARE_PICKER="hypr-share-picker"

readonly YAY_REPO="https://aur.archlinux.org/yay-bin.git"
readonly OH_MY_ZSH_REPO="https://github.com/ohmyzsh/ohmyzsh.git"
readonly OH_MY_ZSH_DIR="$HOME/.oh-my-zsh"
readonly P10K_REPO="https://github.com/romkatv/powerlevel10k.git"
readonly P10K_DIR="$OH_MY_ZSH_DIR/custom/themes/powerlevel10k"

readonly AUTHOR_HOME="/home/shoot"
readonly LOGIN_SHELL="/usr/bin/zsh"
readonly USER_GROUPS="i2c,input,video"
readonly SYSTEM_SERVICES=(NetworkManager bluetooth earlyoom power-profiles-daemon sddm)
readonly USER_SERVICES=(ydotool)

readonly GNOME_INTERFACE="org.gnome.desktop.interface"
readonly GTK_THEME_NAME="adw-gtk3-dark"
readonly CURSOR_THEME_NAME="macOS"
readonly INTERFACE_COLOR_SCHEME="prefer-dark"
readonly INTERFACE_FONT="Google Sans Flex Medium 11 @opsz=11,wght=500"

WITH_APPS=false
DRY_RUN=false

usage() {
  cat <<USAGE
Usage: ./install.sh [--apps] [--dry-run]

Sets up this desktop on a fresh Arch install. Safe to run again.

  --apps      Also install the personal apps in install/packages/apps*.txt
  --dry-run   Print every change without making it
  --help      Show this help
USAGE
}

step() { printf '\n==> %s\n' "$1"; }
note() { printf '    %s\n' "$1"; }
fail() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

run() {
  if $DRY_RUN; then
    printf '    would run:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

parse_arguments() {
  while (($#)); do
    case "$1" in
      --apps) WITH_APPS=true ;;
      --dry-run) DRY_RUN=true ;;
      --help)
        usage
        exit 0
        ;;
      *)
        usage >&2
        fail "unknown option: $1"
        ;;
    esac
    shift
  done
}

check_environment() {
  [[ -f /etc/arch-release ]] || fail "this installer only supports Arch Linux"
  ((EUID != 0)) || fail "run it as your normal user, it calls sudo when needed"
  command -v sudo >/dev/null || fail "sudo is required"
}

install_repo_packages() {
  local packages
  mapfile -t packages <"$1"
  run sudo pacman -S --needed "${packages[@]}"
}

install_aur_packages() {
  local packages
  mapfile -t packages <"$1"
  run yay -S --needed "${packages[@]}"
}

install_yay() {
  command -v yay >/dev/null && return
  local build_dir
  build_dir="$(mktemp -d)"
  run git clone --depth 1 "$YAY_REPO" "$build_dir/yay-bin"
  if $DRY_RUN; then
    note "would build and install yay-bin"
  else
    (cd "$build_dir/yay-bin" && makepkg -si)
  fi
  rm -rf "$build_dir"
}

install_packages() {
  step "Updating the system and installing desktop packages"
  run sudo pacman -Syu
  install_repo_packages "$PACKAGES_DIR/desktop.txt"
  install_yay
  install_aur_packages "$PACKAGES_DIR/desktop-aur.txt"

  $WITH_APPS || return 0
  step "Installing personal apps"
  install_repo_packages "$PACKAGES_DIR/apps.txt"
  install_aur_packages "$PACKAGES_DIR/apps-aur.txt"
}

back_up() {
  local target="$1"
  local backup="$BACKUP_DIR/${target#"$HOME"/}"
  note "backing up $target to $backup"
  run mkdir -p "$(dirname "$backup")"
  run mv "$target" "$backup"
}

link_configs() {
  step "Linking configs"
  local source target
  while read -r source target; do
    source="$DOTFILES/$source"
    target="$HOME/$target"
    [[ -e "$source" ]] || fail "missing in the repo: $source"
    [[ "$(readlink -f "$target")" != "$(readlink -f "$source")" ]] || continue
    if [[ -e "$target" || -L "$target" ]]; then
      back_up "$target"
    fi
    run mkdir -p "$(dirname "$target")"
    run ln -s "$source" "$target"
  done <"$LINKS_FILE"
}

install_assets() {
  step "Installing fonts and wallpaper"
  run mkdir -p "$FONTS_DIR" "$WALLPAPERS_DIR" "$LOCAL_BIN_DIR"
  if [[ -z "$(fc-list 'Google Sans Flex' 2>/dev/null)" ]]; then
    run cp -r "$DOTFILES/fonts/." "$FONTS_DIR/"
    run fc-cache "$FONTS_DIR"
  fi
  run cp --update=none "$DOTFILES"/wallpapers/* "$WALLPAPERS_DIR/"
  if [[ ! -e "$LOCAL_BIN_DIR/$SHARE_PICKER" && ! -L "$LOCAL_BIN_DIR/$SHARE_PICKER" ]]; then
    run ln -s "/usr/bin/$SHARE_PICKER" "$LOCAL_BIN_DIR/$SHARE_PICKER"
  fi
}

create_python_environment() {
  step "Preparing the shell's Python environment"
  [[ -x "$VENV_DIR/bin/python" ]] || run uv venv --python "$PYTHON_VERSION" "$VENV_DIR"
  run uv pip install --python "$VENV_DIR/bin/python" -r "$REQUIREMENTS_FILE"
}

clone_if_missing() {
  [[ -d "$2" ]] || run git clone --depth 1 "$1" "$2"
}

configure_zsh() {
  step "Setting up zsh"
  clone_if_missing "$OH_MY_ZSH_REPO" "$OH_MY_ZSH_DIR"
  clone_if_missing "$P10K_REPO" "$P10K_DIR"
  if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$LOGIN_SHELL" ]]; then
    run sudo usermod --shell "$LOGIN_SHELL" "$USER"
  fi
}

install_system_files() {
  step "Installing system settings"
  local source target
  while IFS= read -r -d '' source; do
    target="/etc/${source#"$INSTALL_DIR"/etc/}"
    cmp -s "$source" "$target" && continue
    run sudo install -D -m 644 --backup=numbered "$source" "$target"
  done < <(find "$INSTALL_DIR/etc" -type f -print0)
}

configure_system() {
  step "Enabling services"
  run sudo usermod -aG "$USER_GROUPS" "$USER"
  run "$DOTFILES/sddm/install.sh"
  run sudo systemctl enable "${SYSTEM_SERVICES[@]}"
  run systemctl --user enable "${USER_SERVICES[@]}"
}

configure_appearance() {
  step "Applying the GTK theme, font and cursor"
  run gsettings set "$GNOME_INTERFACE" gtk-theme "$GTK_THEME_NAME"
  run gsettings set "$GNOME_INTERFACE" color-scheme "$INTERFACE_COLOR_SCHEME"
  run gsettings set "$GNOME_INTERFACE" cursor-theme "$CURSOR_THEME_NAME"
  run gsettings set "$GNOME_INTERFACE" font-name "$INTERFACE_FONT"
}

report_manual_steps() {
  step "Done. Left for you"
  note "Set your screens in hypr/monitors.lua (list them with: hyprctl monitors)"
  note "Install the GPU driver and CPU microcode for this machine"
  note "Restore SSH keys and sign in to your apps: no secrets live in this repo"
  if [[ "$HOME" != "$AUTHOR_HOME" ]]; then
    note "Replace $AUTHOR_HOME with $HOME in these files:"
    git -C "$DOTFILES" grep -lI "$AUTHOR_HOME" -- . ':!install.sh' ':!desktop-shell/installed_listfile' | sed 's/^/      /'
  fi
  note "Reboot and pick Hyprland on the login screen"
}

main() {
  parse_arguments "$@"
  check_environment
  install_packages
  link_configs
  install_assets
  create_python_environment
  configure_zsh
  install_system_files
  configure_system
  configure_appearance
  report_manual_steps
}

main "$@"
