#!/usr/bin/env bash
# Elige un repo con rofi y abre (o retoma) su sesión de tmux en kitty.
# Uso: proyectos.sh | --listar [DIR] | --nombre-sesion NOMBRE
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
REPOS="$HOME/Documentos/repos"

listar() {
  local d
  for d in "$1"/*/; do
    d=${d%/}
    # -e: en un worktree .git es un archivo
    if [ -e "$d/.git" ]; then echo "${d##*/}"; fi
  done
}
nombre_sesion() { echo "${1//[.:]/_}"; } # tmux no admite . ni : en el nombre

case "${1:-}" in
  --listar) listar "${2:-$REPOS}"; exit ;;
  --nombre-sesion) nombre_sesion "$2"; exit ;;
esac

esquema="$HOME/.local/state/caelestia/scheme.json"
colores="$HOME/.cache/hypr-rofi/colores.rasi"
if [ "$esquema" -nt "$colores" ]; then "$AQUI/colores.sh" "$esquema" "$colores" || [ -e "$colores" ]; fi # si falla, sirven los anteriores

mapfile -t repos < <(listar "$REPOS")
i=$(for r in "${repos[@]}"; do
  rama=$(git -C "$REPOS/$r" symbolic-ref --short -q HEAD 2>/dev/null || echo "sin rama")
  printf '%s\n%s\0' "$r" "$rama" |
    sed -z 's/&/\&amp;/g; s/</\&lt;/g; s/\(.*\)\n\(.*\)/<b>\1<\/b>\n<small>\2<\/small>/'
done | rofi -dmenu -i -p Proyectos -sep '\0' -eh 2 -markup-rows -no-custom \
  -format i -theme "$AQUI/proyectos.rasi") || exit 0

r=${repos[$i]}
exec kitty -e tmux new-session -A -s "$(nombre_sesion "$r")" -c "$REPOS/$r"
