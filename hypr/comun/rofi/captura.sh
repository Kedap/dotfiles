#!/usr/bin/env bash
# Capturas de pantalla: las copia, las guarda y avisa.
# Uso: captura.sh [area|ventana|pantalla|escritorio|repetir]; sin argumento, el menú.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
ultima="${XDG_RUNTIME_DIR:-/tmp}/hypr-captura-area" # para "repetir"

# Ventanas a la vista, la activa primero: "X,Y ANCHOxALTO<TAB>título<TAB>clase"
ventanas() {
  hyprctl clients -j | jq -r --argjson m "$(hyprctl monitors -j)" '
    ($m | map(.activeWorkspace.id, .specialWorkspace.id)) as $visibles
    | map(select(.mapped and (.hidden | not) and (.workspace.id | IN($visibles[]))))
    | sort_by(.focusHistoryID)[]
    | ["\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])", (.title, .class | gsub("\\s+"; " "))] | join("\t")'
}

tomar() { # argumentos de grim
  local dir archivo
  dir="$(xdg-user-dir PICTURES)/Capturas de pantalla"
  mkdir -p "$dir"
  archivo="$dir/Captura_$(date +%Y-%m-%d_%H-%M-%S).png"
  grim "$@" "$archivo"
  wl-copy --type image/png <"$archivo"
  notify-send -a Captura -i "$archivo" "Captura copiada" "${archivo##*/}" || true
}

area() {
  local g rc=0 primary
  primary=$(sed -n 's/^ *primary: \(#[0-9a-f]*\);/\1/p' "$HOME/.cache/hypr-rofi/colores.rasi" 2>/dev/null) || true
  # Congela la pantalla mientras eliges. Un clic sin arrastrar toma la ventana.
  hyprpicker -r -z >/dev/null 2>&1 &
  trap "kill $! 2>/dev/null || true" EXIT # también si algo falla: no dejar la pantalla congelada
  sleep 0.2
  g=$(ventanas | cut -f1 | slurp -d -w 2 -b '#00000066' -s '#00000000' -B '#00000000' -c "${primary:-#ffffff}ff") || rc=$?
  if [ $rc = 0 ]; then
    echo "$g" >"$ultima"
    tomar -g "$g"
  fi
}

ventana() {
  local lista i
  lista=$(ventanas)
  i=$(cut -f2,3 <<<"$lista" | escapar |
    awk -F'\t' '{ printf "<b>%s</b>&#10;<small>%s</small>\n", $1, $2 }' |
    elegir captura-ventana -p "Capturar ventana" -markup-rows -eh 2) || return $?
  sleep 0.2 # que el menú desaparezca
  tomar -g "$(sed -n "$((i + 1))p" <<<"$lista" | cut -f1)"
}

capturar() {
  case $1 in
    area) area ;;
    ventana) ventana ;;
    pantalla) tomar -o "$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')" ;;
    escritorio) tomar ;;
    repetir) if [ -s "$ultima" ]; then tomar -g "$(<"$ultima")"; else area; fi ;;
    *) echo "captura.sh: no conozco «$1»" >&2; exit 2 ;;
  esac
}

if [ -n "${1:-}" ]; then capturar "$1"; exit; fi

preparar_colores
modos=(area ventana pantalla escritorio repetir)
fila() { printf "%s  <span font='Google Sans Flex,Rubik 12'><b>%s</b>   %s</span>\n" "$1" "$2" "$3"; }
rc=0
i=$({
  fila 󰩭 a 'Área'
  fila 󰖲 v 'Ventana'
  fila 󰍹 p 'Esta pantalla'
  fila 󰍺 e 'Todo el escritorio'
  fila 󰑐 r 'Repetir la última área'
} | elegir captura -p Capturar -markup-rows \
  -kb-custom-1 a -kb-custom-2 v -kb-custom-3 p -kb-custom-4 e -kb-custom-5 r) || rc=$?
case $rc in
  0) ;;
  1[0-4]) i=$((rc - 10)) ;;
  *) exit $rc ;;
esac
sleep 0.2 # que el menú desaparezca
capturar "${modos[i]}"
