# Hyprland: tres perfiles

Diseño: `docs/superpowers/specs/2026-12-22-hyprland-tres-perfiles-design.md`.

| Perfil | Dónde | Qué es |
| --- | --- | --- |
| caelestia | CachyOS (laptop y escritorio) | caelestia tal cual, extendido solo por sus archivos de usuario |
| lab | sesión SDDM aparte en CachyOS | espacio libre para explorar (fase 2) |
| lite | Fedora (laptop y PC del trabajo) | el código del lab en modo ligero (fase 4) |

- `comun/`: lo compartido por los tres perfiles (tabla de atajos `atajos.lua`, rofi, wallpaper).
- `caelestia/`: `hypr-user.lua`, `hypr-vars.lua` y `shell.json`, que caelestia lee desde `~/.config/caelestia/`.

Los scripts y `hypr-user.lua` buscan el repo en `$DOTFILES`; si no está definida,
en `~/Documentos/repos/dotfiles`.

## Instalar el perfil caelestia

```sh
hypr/caelestia/instalar.sh
hyprctl reload && hyprctl configerrors
```

El instalador enlaza los tres archivos en `~/.config/caelestia/`. Si ya había un
archivo real, lo renombra a `<archivo>.respaldo-FECHA`. Correrlo otra vez no
cambia nada.

## Volver atrás

```sh
cd ~/.config/caelestia
for a in hypr-user.lua hypr-vars.lua shell.json; do
  [ -L "$a" ] && rm "$a"
  r=$(ls -t "$a".respaldo-* 2>/dev/null | head -1) && mv "$r" "$a"
done
hyprctl reload
```
