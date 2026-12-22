#!/usr/bin/env bash
# Installs the Kanagawa Wave Blur SDDM theme config.
# Run as your normal user; it calls sudo internally where root is needed.
set -euo pipefail

DOTFILES_SDDM="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_NAME="sddm-astronaut-theme"
THEME_DIR="/usr/share/sddm/themes/$THEME_NAME"
THEME_REPO="https://github.com/keyitdev/sddm-astronaut-theme.git"
THEME_CONFIG="Themes/matugen.conf"
FONT_PACKAGE="ttf-iosevkaterm-nerd"
SDDM_CONFIG="/etc/sddm.conf"

if [[ ! -d "$THEME_DIR" ]]; then
  echo "==> Downloading the SDDM theme"
  sudo git clone --depth 1 "$THEME_REPO" "$THEME_DIR"
fi

if ! pacman -Qq "$FONT_PACKAGE" >/dev/null 2>&1; then
  echo "==> Installing IosevkaTerm Nerd Font system-wide"
  sudo mkdir -p /usr/share/fonts/iosevka-term-nerd
  sudo cp -f "$HOME"/.local/share/fonts/IosevkaTermNerdFont*.ttf /usr/share/fonts/iosevka-term-nerd/
  sudo fc-cache -f >/dev/null
fi

echo "==> Copying the wave background into the theme"
sudo cp -f "$DOTFILES_SDDM/kanagawa_wave.jpg" "$THEME_DIR/Backgrounds/kanagawa_wave.jpg"

echo "==> Copying the Kanagawa config over the theme's active config"
sudo cp -f "$DOTFILES_SDDM/matugen.conf" "$THEME_DIR/$THEME_CONFIG"
sudo sed -i "s|^ConfigFile=.*|ConfigFile=$THEME_CONFIG|" "$THEME_DIR/metadata.desktop"

echo "==> Switching /etc/sddm.conf to sddm-astronaut-theme"
if grep -qs '^Current=' "$SDDM_CONFIG"; then
  sudo sed -i "s/^Current=.*/Current=$THEME_NAME/" "$SDDM_CONFIG"
else
  printf '[Theme]\nCurrent=%s\n' "$THEME_NAME" | sudo tee -a "$SDDM_CONFIG" >/dev/null
fi

echo "==> Done. Preview without logging out:"
echo "    sddm-greeter --test-mode --theme $THEME_DIR"
echo "==> Or just reboot to see it for real."
