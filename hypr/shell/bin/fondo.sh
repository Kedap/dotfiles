#!/usr/bin/env bash
# Cambia el fondo y genera con él los colores de todo el escritorio. La pantalla de
# bloqueo lleva otra imagen, con sus propios colores.
# Uso: fondo.sh CARPETA     una al azar para el escritorio y otra para el bloqueo
#      fondo.sh IMAGEN      solo el escritorio
#      fondo.sh '#rrggbb'   solo los colores
#      fondo.sh --bloqueo IMAGEN | CARPETA   solo el bloqueo
set -euo pipefail
SHELL_DIR=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
cache="$HOME/.cache/hypr-shell"
mkdir -p "$cache"

colores() { # PLANTILLAS IMAGEN|COLOR
  local opciones=(--config "$SHELL_DIR/matugen/$1" --type scheme-tonal-spot --mode dark)
  # matugen falla antes de escribir: con una imagen rota quedan los colores de antes
  if [[ $2 == '#'* ]]; then matugen color hex "$2" "${opciones[@]}" >/dev/null
  else matugen image "$2" "${opciones[@]}" --source-color-index 0 >/dev/null; fi
}
bloqueo() { colores bloqueo.toml "$1" && ln -sfn "$(readlink -f "$1")" "$cache/fondo-bloqueo"; }

solo_bloqueo=
if [ "${1:-}" = --bloqueo ]; then solo_bloqueo=1; shift; fi
ruta=${1:?falta la imagen, la carpeta o el color}
otra=
if [ -d "$ruta" ]; then
  mapfile -t elegidas < <(find -L "$ruta" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | shuf -n 2)
  [ ${#elegidas[@]} -gt 0 ] || { echo "fondo.sh: no hay imágenes en $ruta" >&2; exit 1; }
  ruta=${elegidas[0]}
  otra=${elegidas[1]:-$ruta}
elif [[ $ruta != '#'* ]] && [ ! -f "$ruta" ]; then
  echo "fondo.sh: no existe $ruta" >&2; exit 1
fi
if [ -n "$solo_bloqueo" ]; then bloqueo "$ruta" || exit 1; exit 0; fi

colores config.toml "$ruta" || exit 1
if [[ $ruta == '#'* ]]; then
  colores bloqueo.toml "$ruta" || true
else
  [ -e "$cache/fondo-bloqueo" ] || otra=${otra:-$ruta}
  if [ -n "$otra" ]; then bloqueo "$otra" || true; fi
  ln -sfn "$(readlink -f "$ruta")" "$cache/fondo"
  # El nuevo aparece antes de quitar el anterior, para que no parpadee
  pidfile="${XDG_RUNTIME_DIR:-/tmp}/hypr-shell-swaybg-${HYPRLAND_INSTANCE_SIGNATURE:-x}"
  anterior=$(cat "$pidfile" 2>/dev/null || true)
  setsid swaybg -m fill -i "$ruta" >/dev/null 2>&1 &
  echo $! >"$pidfile"
  sleep 0.5
  if [ -n "$anterior" ] && [ "$(cat "/proc/$anterior/comm" 2>/dev/null)" = swaybg ]; then kill "$anterior"; fi
fi

# Los iconos de la barra, con los pasteles de este fondo
mkdir -p "$cache/iconos"
for f in "$SHELL_DIR"/waybar/iconos/*.svg; do sed -f "$cache/iconos.sed" "$f" >"$cache/iconos/${f##*/}"; done
if [ "${HYPR_PERFIL:-}" = lite ]; then cp "$cache/iconos/cerezas.svg" "$cache/iconos/logo.svg"; fi

# Foto de perfil para el bloqueo, sin marco y con la silueta de galleta de Material 3
if [ ~/.face -nt "$cache/avatar.png" ]; then
  galleta=$(awk 'BEGIN { for (i = 0; i < 360; i++) { t = i * 3.14159265 / 180
    r = 151 + 7 * cos(9 * t); printf "%.1f,%.1f ", 160 + r * sin(t), 160 - r * cos(t) } }')
  magick ~/.face -auto-orient -fuzz 12% -trim +repage -resize 320x320^ -gravity north -extent 320x320 \
    \( -size 320x320 xc:black -fill white -draw "polygon $galleta" \) \
    -alpha off -compose CopyOpacity -composite "png:$cache/avatar.tmp" 2>/dev/null &&
    mv "$cache/avatar.tmp" "$cache/avatar.png" || rm -f "$cache/avatar.tmp"
fi

# Que cada programa lea los colores nuevos; el que no esté corriendo se ignora
pkill -USR2 -x waybar || true
if pgrep -x mako >/dev/null; then timeout 2 makoctl reload >/dev/null 2>&1 || true; fi
hyprctl reload >/dev/null 2>&1 || true
