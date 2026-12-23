# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

(The real surfaces are Linux desktop components: Hyprland (Lua config), waybar styled with GTK CSS, eww, mako, and rofi. Web is used only for the HTML mockups that choose the direction.)

## Stack

Three profiles (see docs/superpowers/specs/2026-12-22-hyprland-tres-perfiles-design.md): caelestia unchanged except through its user files; lab and lite share one codebase built on Hyprland ≥ 0.57 (Lua config) + waybar + eww + mako + rofi + hyprlock/hypridle + rbw/rofi-rbw. Colors are Material You, generated from the wallpaper (matugen in the lite version, caelestia's scheme in the full one).

## Users

A single user: the owner of these dotfiles, a developer who lives in the terminal (fish, tmux with an agents panel for Claude/Codex/pi, nixvim, yazi). Their workday mixes terminal, browser, WhatsApp, and pasting passwords from Bitwarden into apps outside the browser.

## Product Purpose

Three Hyprland profiles for working:

- **Caelestia:** CachyOS disk and the desktop computer. Stays as it is; only non-invasive customizations.
- **Lab:** CachyOS and the desktop, as a separate SDDM session. A free space to explore its own desktop, isolated from caelestia.
- **Lite:** Fedora laptop disk and the work PC (Fedora, where ML4W is used today). The lab's code in a light mode.

Success: the same keybindings on all three machines, and never having to think about the desktop.

## Positioning

The lite version must feel like "a light caelestia", not like ML4W (the user dislikes its look). Both versions share caelestia's keybindings and special workspaces (Super+Shift+D communication, Super+M music, Super+Shift+R todo, Ctrl+Shift+Esc monitor).

## Operating Context

- Laptop with an Intel Iris Xe and 16 GB of RAM; Spanish keyboard layout `latam`.
- input-remapper layer (`<>` key + hjkl = arrows, AltGr + a/s/d = Enter/acute/ç) only on the laptop's built-in keyboard; the work PC has a Vial keyboard.
- Day-to-day work pain points: copying and pasting into WhatsApp, and entering Bitwarden passwords outside the browser.

## Capabilities and Constraints

- **Lite version resource budget: under 100 MB of RAM** for the bar, launcher, notifications, and wallpaper combined (Hyprland not included). Caelestia uses ~340 MB.
- The lite version must install on Fedora from official repos or COPR, with no AUR and no caelestia. Hyprland ≥ 0.55 on Fedora requires a COPR that bundles Lua 5.5 (to be verified).
- Bitwarden is the only password source (gopass retired).
- Undecided: Thunderbird filters (out of scope for now).

## Product Principles

1. Same muscle memory everywhere: one shared keybindings module.
2. Every component in the lite version justifies what it consumes.
3. Visually part of caelestia's family, never generic.
4. Hands on the home row: everything reachable from the keyboard.
