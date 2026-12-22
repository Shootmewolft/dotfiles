hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Shell: Edit user keybinds"} )

-- Keyboard window resize (SUPER+ALT+arrows)
hl.bind("SUPER + ALT + Left", hl.dsp.window.resize({ x = -20, y = 0, relative = true }),
    { repeating = true, description = "Window: Resize narrower" })
hl.bind("SUPER + ALT + Right", hl.dsp.window.resize({ x = 20, y = 0, relative = true }),
    { repeating = true, description = "Window: Resize wider" })
hl.bind("SUPER + ALT + Up", hl.dsp.window.resize({ x = 0, y = -20, relative = true }),
    { repeating = true, description = "Window: Resize shorter" })
hl.bind("SUPER + ALT + Down", hl.dsp.window.resize({ x = 0, y = 20, relative = true }),
    { repeating = true, description = "Window: Resize taller" })

-- Toggle split orientation between vertical/horizontal (dwindle layout)
hl.bind("SUPER + ALT + T", hl.dsp.layout("togglesplit"),
    { description = "Window: Toggle split orientation" })

-- Handy - Toggle local transcription
hl.bind(
    "SUPER + Z",
    hl.dsp.exec_cmd("pkill -USR2 -x handy"),
    { description = "Handy: Toggle transcription" }
)

-- Obsidian on SUPER+N (replaces the right sidebar toggle from hyprland/keybinds.lua)
hl.unbind("SUPER + N")
hl.bind("SUPER + N", hl.dsp.exec_cmd("obsidian"), { description = "App: Obsidian" })

-- Hyprland 0.57: Quickshell's searchToggleRelease fires on Super release even after
-- a SUPER+key combo. Use a native release bind instead, which only fires on a lone tap.
-- searchToggleRelease toggles on the release event; searchToggle only reacts to press.
hl.unbind("SUPER + SUPER_L")
hl.unbind("SUPER + SUPER_R")
hl.bind("SUPER_L", hl.dsp.global("quickshell:searchToggleRelease"), { release = true, description = "Shell: Toggle search" })
hl.bind("SUPER_R", hl.dsp.global("quickshell:searchToggleRelease"), { release = true })

hl.unbind("SUPER + W")
hl.bind("SUPER + W", hl.dsp.exec_cmd("helium-browser"), { description = "App: Browser" })

hl.unbind("SUPER + G")
