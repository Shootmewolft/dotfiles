# spotifast

Only the theme is tracked here, symlinked into `~/.config/spotifast/themes/`:

- `themes/Kanagawa Wave.json` — Kanagawa Wave accents over neutral greys anchored at `#0E0E0E`

`settings.json` is not tracked: Spotifast rewrites it constantly (volume, window
sizes, last context) and it holds account state. Set these from the app instead:

| Setting | Value |
|---|---|
| Theme | `Kanagawa Wave` (`custom_theme`) |
| Accent from album art | off (`accent_from_art: false`) |

The `window` and `panel` colours carry `d9` alpha for Hyprland blur. Blur also
needs a `no_blur = false` window rule for class `spotifast` in
`hypr/custom/rules.lua`.

## New machine

```sh
D=~/dev/config/dotfiles/spotifast
mkdir -p ~/.config/spotifast/themes
ln -sfn "$D/themes/Kanagawa Wave.json" ~/.config/spotifast/themes/"Kanagawa Wave.json"
spotifast reload-themes
```
