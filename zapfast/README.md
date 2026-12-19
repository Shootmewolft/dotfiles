# zapfast

Only the look is tracked here:

- `themes/Kanagawa Wave.json` — Kanagawa Wave accents over neutral greys anchored at `#0E0E0E`; both chat bubbles are neutral grey
- `chat-wallpaper.jpg` — the Great Wave from `hypr/hyprlock/assets/kanagawa-wave.jpg`, greyscale, blurred and remapped to `#0C0C0C`–`#161616` so it stays darker than both bubbles (`#1C1C1C`, `#262626`)

`settings.json` and `accounts.json` are not tracked: they hold account state,
the last open chat and window geometry. Set these from the app instead:

| Setting | Value |
|---|---|
| Theme | `Kanagawa Wave` (`custom_theme`) |
| Send read receipts | off (`send_read_receipts: false`) |
| Notification content | on (`notification_content: true`); off also hides the sender |
| Download folder | `~/Pictures/WhatsApp` (`download_folder`) |
| Chat wallpaper | on, image `~/Pictures/Wallpapers/zapfast-chat-wave.jpg` |

The wallpaper image has to be picked from the app (Settings → Wallpaper →
Choose a wallpaper image); writing `wallpaper_image` by hand is ignored.

Regenerate the wallpaper:

```sh
magick ~/dev/config/dotfiles/hypr/hyprlock/assets/kanagawa-wave.jpg \
  -resize 1080x1440^ -gravity center -extent 1080x1440 \
  -colorspace Gray -blur 0x14 +level 4.3%,9.5% -colorspace sRGB \
  -quality 95 ~/dev/config/dotfiles/zapfast/chat-wallpaper.jpg
```

## New machine

```sh
D=~/dev/config/dotfiles/zapfast
mkdir -p ~/.config/zapfast/themes ~/Pictures/Wallpapers ~/Pictures/WhatsApp
ln -sfn "$D/themes/Kanagawa Wave.json" ~/.config/zapfast/themes/"Kanagawa Wave.json"
ln -sfn "$D/chat-wallpaper.jpg" ~/Pictures/Wallpapers/zapfast-chat-wave.jpg
zapfast reload-themes
```
