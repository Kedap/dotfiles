# Caelestia

La config de Hyprland para caelestia vive en [hyprd4n](https://github.com/Kedap/hyprd4n), aquí el submódulo `hypr/`: ver
su README. Aquí quedan las capturas y la config de
fish (`overwrites/fish-config.fish`).

## Capturas

![Editor](./img/code.png)
![Paneles](./img/showpanels.png)
![Fondo](./img/wallpaper.png)

## Shell de fish (config.fish)

Reemplaza el `fish/config.fish` de caelestia-dots por una versión con:

- Función `y` (cd al salir de yazi).
- Aliases de nvim apuntando al build custom en `dotfiles/nixvim/result/bin/nvim`
  (ajustar la ruta si cambia en la máquina destino).
- Aliases basados en `eza`/`bat` (`ls`, `la`, `ll`, `lg`, `lt`, `lw`, `less`, `icat`).
- `set -U fish_greeting` (desactiva el greeting — ver nota abajo).
- PATH de Herd Lite, pnpm y Antigravity CLI.
- `zoxide init fish` (sin override del builtin `cd`, a diferencia del upstream).

Reemplazar `~/.config/fish/config.fish` completo con `overwrites/fish-config.fish`.

**Nota:** no se versionan `fish/fish_plugins` ni los archivos vendorizados por
Fisher en `fish/functions`/`fish/completions` — ya están gestionados en
`dotfiles/fish/fish_plugins`. Basta con correr `fisher update` en la máquina
destino después de copiar ese manifiesto.

## Archivos eliminados respecto a upstream

Estos no requieren copiar nada, solo borrarlos en la instalación destino:

- `fastfetch/config.jsonc` — ya no se usa el override de fastfetch de caelestia-dots.
- `fish/functions/fish_greeting.fish` — el ASCII greeting personalizado se
  quitó, consistente con `set -U fish_greeting` en `fish-config.fish`.
