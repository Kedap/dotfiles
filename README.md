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

## Instalar un equipo

```sh
./install.sh --maquina laptop            # o trabajo, o externo
./install.sh --maquina laptop --simular  # dice qué haría, sin escribir nada
./install.sh --revisar                   # dice qué falta o cambió en este equipo
```

| Equipo | Distribución | Sesión |
| --- | --- | --- |
| `laptop` | Fedora | lite |
| `trabajo` | Fedora | lite |
| `externo` | Arch o derivada, en un disco externo | lab |

Instala el escritorio, la isla, las figuras del bloqueo, tmux con sus plugins, hyprghost y los fondos, y
enlaza los ajustes de [`maquinas/`](maquinas/README.md). Se puede repetir, no toca `~/.config/hypr` y
guarda lo que reemplaza en `~/.local/state/dotfiles`. Tú confirmas `sudo` y los paquetes; en Fedora
usa un COPR de un particular (`lionheartp/Hyprland`).

## Qué hay

| Carpeta | Qué es |
| --- | --- |
| [`hypr/`](https://github.com/Kedap/hyprd4n) | Hyprland: barra, isla, menús, avisos y bloqueo |
| [`maquinas/`](maquinas/README.md) | ajustes de cada equipo |
| `nixvim/` | Neovim con Nix |
| `home/` | copia de `~`: tmux, agentes (Claude Code, Codex, pi) y scripts |
| `fish/`, `starship.toml`, `ghostty/`, `kitty.conf` | terminal y shell |
| `input-remapper/` | capas del teclado de la laptop |
| `wallpapers/` | fondos de día y de noche |
| `caelestia/`, `ml4w-overwrites/` | ajustes para esos escritorios |
| `awesome/`, `qtile/`, `sway/`, `xmonad/`, `hyprland/` | escritorios anteriores |

[`BACKUP.md`](BACKUP.md) explica cómo se respalda y se restaura el equipo.

## Cambiar algo del escritorio

Lo propio de un equipo va en [`maquinas/`](maquinas/README.md). Lo demás está en `hypr/`.

Se hace commit en `hypr/` y luego aquí se guarda a qué versión apunta:

```sh
git -C hypr push
git commit -m "chore: actualizar hyprd4n" hypr
```

## Mochila Mode

Consulta la [guía de Mochila Mode](docs/mochila-mode.md) para usar tmux desde
Termux con la laptop cerrada y recibir avisos de agentes en Android.
