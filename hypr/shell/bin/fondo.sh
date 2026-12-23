#!/usr/bin/env bash
# Cambia el fondo y genera con él los colores de todo el lab.
# Uso: fondo.sh IMAGEN | CARPETA (elige una al azar) | '#rrggbb' (solo colores)
set -euo pipefail
SHELL_DIR=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
cache="$HOME/.cache/hypr-shell"
ruta=${1:?falta la imagen, la carpeta o el color}
mkdir -p "$cache"

if [ -d "$ruta" ]; then
  carpeta=$ruta
  ruta=$(find -L "$carpeta" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | shuf -n 1)
  [ -n "$ruta" ] || { echo "fondo.sh: no hay imágenes en $carpeta" >&2; exit 1; }
fi

opciones=(--config "$SHELL_DIR/matugen/config.toml" --type scheme-tonal-spot --mode dark)
if [[ $ruta == '#'* ]]; then
  matugen color hex "$ruta" "${opciones[@]}" >/dev/null || exit 1
else
  # matugen falla antes de escribir: con una imagen rota quedan los colores de antes
  matugen image "$ruta" "${opciones[@]}" --source-color-index 0 >/dev/null || exit 1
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
