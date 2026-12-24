<div align="center">

# Dotfiles

Mi configuración y los scripts que uso a diario.

[![hyprd4n: mi escritorio de Hyprland](https://raw.githubusercontent.com/Kedap/hyprd4n/main/docs/img/musica.webp)](https://github.com/Kedap/hyprd4n)

El escritorio vive en su propio repo: **[hyprd4n](https://github.com/Kedap/hyprd4n)**

</div>

## Clonar

`hypr/` es un submódulo:

```sh
git clone --recurse-submodules https://github.com/Kedap/dotfiles ~/Documentos/repos/dotfiles
```

¿Ya lo tenías clonado? Después de `git pull`, **y antes de cerrar sesión**, trae el escritorio:

```sh
git submodule update --init
```

Si solo te interesa el escritorio, no necesitas este repo: usa [hyprd4n](https://github.com/Kedap/hyprd4n).

## Qué hay

| Carpeta | Qué es |
| --- | --- |
| [`hypr/`](https://github.com/Kedap/hyprd4n) | Hyprland: barra, isla, menús, avisos y bloqueo |
| `nixvim/` | Neovim con Nix |
| `home/` | copia de `~`: tmux, agentes (Claude Code, Codex, pi) y scripts |
| `fish/`, `starship.toml`, `ghostty/`, `kitty.conf` | terminal y shell |
| `input-remapper/` | capas del teclado de la laptop |
| `wallpapers/` | fondos de día y de noche |
| `caelestia/`, `ml4w-overwrites/` | ajustes para esos escritorios |
| `awesome/`, `qtile/`, `sway/`, `xmonad/`, `hyprland/` | escritorios anteriores |

[`BACKUP.md`](BACKUP.md) explica cómo se respalda y se restaura el equipo.

## Cambiar algo del escritorio

Se hace commit en `hypr/` y luego aquí se guarda a qué versión apunta:

```sh
git -C hypr push
git commit -m "chore: actualizar hyprd4n" hypr
```
