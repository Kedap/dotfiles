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
nombre_sesion() { # tmux no admite . ni : en el nombre; "a.b" no debe caer en la sesión de "a_b"
  local n=${1//[.:]/_}
  while [ "$n" != "$1" ] && [ -e "$REPOS/$n" ]; do n+=_; done
  echo "$n"
}

case "${1:-}" in
  --listar) listar "${2:-$REPOS}"; exit ;;
  --nombre-sesion) nombre_sesion "$2"; exit ;;
esac

source "$AQUI/comun.sh"
preparar_colores

mapfile -t repos < <(listar "$REPOS")
i=$(for r in "${repos[@]}"; do
  rama=$(git -C "$REPOS/$r" symbolic-ref --short -q HEAD 2>/dev/null || echo "sin rama")
  printf '%s\n%s\0' "$r" "$rama" |
    sed -z 's/&/\&amp;/g; s/</\&lt;/g; s/\(.*\)\n\(.*\)/<b>\1<\/b>\n<span size="small" alpha="70%">\2<\/span>/'
done | elegir proyectos -p Proyectos -sep '\0' -eh 2 -markup-rows) || exit $?

r=${repos[$i]}
dir="$REPOS/$r"
sesion=$(nombre_sesion "$r")
# Una sesión nueva empieza con tres paneles: el grande, uno debajo y una columna a la derecha.
# Los divide el mismo tmux que abre kitty, ya con el tamaño de la ventana.
dividir=()
tmux has-session -t "=$sesion" 2>/dev/null ||
  dividir=(';' split-window -h -l 31% -c "$dir"
    ';' split-window -v -l 28% -t '{left}' -c "$dir"
    ';' select-pane -t '{top-left}')
exec kitty -e tmux new-session -A -s "$sesion" -c "$dir" "${dividir[@]}"
