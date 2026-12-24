#!/usr/bin/env bash
# Capturas y grabaciones de pantalla: las copia, las guarda y avisa.
# Uso: captura.sh [area|ventana|pantalla|escritorio|repetir]
#                 [grabar-area|grabar|grabar-sonido|detener|estado]
# Sin argumento, el menú. "estado" es el JSON para waybar.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
ultima="${XDG_RUNTIME_DIR:-/tmp}/hypr-captura-area" # para "repetir"
grabacion="${XDG_RUNTIME_DIR:-/tmp}/hypr-grabacion" # "PID ARCHIVO" mientras se graba
cierre=0.6 # el menú tarda 0.4 s en desvanecerse; con menos sale en la captura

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

monitor() { hyprctl monitors -j | jq -r '.[] | select(.focused) | .name'; }

elegir_area() { # imprime "X,Y ANCHOxALTO"; falla si se cancela
  local primary
  primary=$(sed -n 's/^ *primary: \(#[0-9a-f]*\);/\1/p' "$HOME/.cache/hypr-rofi/colores.rasi" 2>/dev/null) || true
  # Congela la pantalla mientras eliges. Un clic sin arrastrar toma la ventana.
  hyprpicker -r -z >/dev/null 2>&1 &
  trap "kill $! 2>/dev/null || true" EXIT # también si algo falla: no dejar la pantalla congelada
  sleep 0.2
  ventanas | cut -f1 | slurp -d -w 2 -b '#00000066' -s '#00000000' -B '#00000000' -c "${primary:-#ffffff}ff"
}

area() {
  local g
  g=$(elegir_area) || return 0
  echo "$g" >"$ultima"
  tomar -g "$g"
}

# El PID puede ser ya de otro programa: también tiene que llamarse como el grabador
grabando() {
  local pid
  read -r pid _ 2>/dev/null <"$grabacion" && [[ $(cat "/proc/$pid/comm" 2>/dev/null) == gpu-screen-reco* ]]
}
barra() { pkill -RTMIN+10 -x waybar || true; }

grabar() { # argumentos de gpu-screen-recorder
  local dir archivo pid
  if grabando; then return; fi
  dir="$(xdg-user-dir VIDEOS)/Grabaciones"
  mkdir -p "$dir"
  archivo="$dir/Grabacion_$(date +%Y-%m-%d_%H-%M-%S).mp4"
  # Lo que va en segundo plano ignora SIGINT, que es como se detiene
  env --default-signal=INT gpu-screen-recorder "$@" -f 60 -fallback-cpu-encoding yes -o "$archivo" </dev/null >/dev/null 2>"$grabacion.log" &
  pid=$!
  echo "$pid $archivo" >"$grabacion"
  sleep 1
  if ! grabando; then
    rm -f "$grabacion"
    notify-send -a Captura "No se pudo grabar" "$(tail -n 1 "$grabacion.log")" || true
    return 1
  fi
  barra
  # En el lab el punto rojo de la barra ya lo dice, y el aviso saldría en el video
  if [ "${HYPR_PERFIL:-caelestia}" = caelestia ]; then
    notify-send -a Captura "Grabando la pantalla" "Para terminar: Print y luego g" || true
  fi
}

detener() {
  local pid archivo
  if ! grabando; then rm -f "$grabacion"; barra; return; fi
  read -r pid archivo <"$grabacion"
  kill -INT "$pid"
  for _ in {1..300}; do grabando || break; sleep 0.1; done # termina de escribir el video
  if grabando; then
    notify-send -a Captura "La grabación no termina" "Sigue escribiendo: ${archivo##*/}" || true
    return 1
  fi
  rm -f "$grabacion"
  barra
  if [ ! -s "$archivo" ]; then
    notify-send -a Captura "La grabación no se guardó" "$(tail -n 1 "$grabacion.log")" || true
    return 1
  fi
  jq -rn --arg f "$archivo" '"file://" + ($f | split("/") | map(@uri) | join("/"))' | wl-copy --type text/uri-list
  notify-send -a Captura "Grabación guardada y copiada" "${archivo##*/}" || true
}

ventana() {
  local lista i
  lista=$(ventanas)
  i=$(cut -f2,3 <<<"$lista" | escapar |
    awk -F'\t' '{ printf "<b>%s</b>&#10;<span size=\"small\" alpha=\"70%%\">%s</span>\n", $1, $2 }' |
    elegir captura-ventana -p "Capturar ventana" -markup-rows -eh 2) || return $?
  sleep "$cierre"
  tomar -g "$(sed -n "$((i + 1))p" <<<"$lista" | cut -f1)"
}

capturar() {
  case $1 in
    area) area ;;
    ventana) ventana ;;
    pantalla) tomar -o "$(monitor)" ;;
    escritorio) tomar ;;
    repetir) if [ -s "$ultima" ]; then tomar -g "$(<"$ultima")"; else area; fi ;;
    grabar-area)
      local g
      g=$(elegir_area) || return 0
      grabar -w region -region "$(sed -E 's/^(-?[0-9]+),(-?[0-9]+) (.+)$/\3+\1+\2/' <<<"$g")" ;;
    grabar) grabar -w "$(monitor)" ;;
    grabar-sonido) grabar -w "$(monitor)" -a default_output ;;
    detener) detener ;;
    estado)
      if grabando; then echo '{"text": " ", "class": "grabando", "tooltip": "Grabando. Clic para terminar"}'
      else echo '{"text": ""}'; fi ;;
    *) echo "captura.sh: no conozco «$1»" >&2; exit 2 ;;
  esac
}

if [ -n "${1:-}" ]; then capturar "$1"; exit; fi

preparar_colores
modos=(area ventana pantalla escritorio repetir)
fila_inicial=0
if grabando; then modos+=(detener); fila_inicial=5
elif command -v gpu-screen-recorder >/dev/null; then modos+=(grabar-area grabar grabar-sonido); fi
fila() { printf "%s  <span font='Google Sans Flex,Rubik 13' rise='2pt'><b>%s</b>   %s</span>\n" "$1" "$2" "$3"; }
rc=0
i=$({
  fila 󰩭 a 'Área'
  fila 󰖲 v 'Ventana'
  fila 󰍹 p 'Esta pantalla'
  fila 󰍺 e 'Todo el escritorio'
  fila 󰑐 r 'Repetir la última área'
  case ${modos[5]:-} in
    detener) fila 󰓛 g 'Detener la grabación' ;;
    grabar-area)
      fila 󰑊 g 'Grabar un área'
      fila 󰻂 t 'Grabar esta pantalla'
      fila 󰕾 s 'Grabar esta pantalla con sonido' ;;
  esac
} | elegir captura -p Capturar -markup-rows -selected-row $fila_inicial \
  -kb-custom-1 a -kb-custom-2 v -kb-custom-3 p -kb-custom-4 e -kb-custom-5 r \
  -kb-custom-6 g -kb-custom-7 t -kb-custom-8 s) || rc=$?
case $rc in
  0) ;;
  1[0-7]) i=$((rc - 10)) ;;
  *) exit $rc ;;
esac
sleep "$cierre"
if [ -n "${modos[i]:-}" ]; then capturar "${modos[i]}"; fi
