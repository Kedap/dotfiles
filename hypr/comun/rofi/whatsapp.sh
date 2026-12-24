#!/usr/bin/env bash
# Chats de WhatsApp: primero los que tienen apodo y luego los recientes. Lo que no esté
# en la lista lo busca WhatsApp. Alt+A pone, cambia o quita el apodo del chat señalado.
# Los nombres los guarda shell/bin/chat-whatsapp.py.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

chat="$AQUI/../../shell/bin/chat-whatsapp.py"
apodos="${XDG_CONFIG_HOME:-$HOME/.config}/hypr-shell/alias-whatsapp" # apodo = Nombre completo
recientes="${XDG_STATE_HOME:-$HOME/.local/state}/hypr-rofi/chats"

# Lo que se ve y, tras un tabulador, el nombre del chat. Cualquiera de los dos archivos puede faltar.
listar() {
  { sed 's/^/a/' "$apodos" 2>/dev/null || true; sed 's/^/r/' "$recientes" 2>/dev/null || true; } | awk '
    function limpiar(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    /^a/ {
      s = limpiar(substr($0, 2)); p = index(s, "=")
      apodo = limpiar(substr(s, 1, p - 1)); nombre = limpiar(substr(s, p + 1))
      if (p && s !~ /^#/ && apodo != "" && nombre != "") { print apodo " · " nombre "\t" nombre; con[nombre] = 1 }
      next
    }
    { s = substr($0, 2); if (s != "" && !(s in con)) print s "\t" s }'
}

apodar() { # NOMBRE
  local actual nuevo rc=0 resto
  actual=$(listar | awk -F'\t' -v ORS= '$2 == ENVIRON["nombre"] && $1 != $2 { print substr($1, 1, length($1) - length($2) - 3); exit }')
  nuevo=$(rofi -dmenu -format f -theme "$AQUI/whatsapp.rasi" -theme-str 'entry { placeholder: "Vacío para quitarlo"; }' \
    -p Apodo -filter "$actual" -mesg "Apodo para <b>$(escapar <<<"$1")</b> · <b>Ctrl+W</b> vacía el campo" </dev/null) || rc=$?
  if [ $rc -ge 20 ]; then exit $rc; fi # clic en el riel
  if [ $rc -ne 0 ]; then return; fi
  nuevo=$(sed -E 's/=/ /g; s/^[[:space:]#]+//; s/[[:space:]]+/ /g; s/ $//' <<<"$nuevo")
  # Un apodo por chat y un chat por apodo; lo demás del archivo se queda como está
  resto=$(nuevo=$nuevo awk '
    function limpiar(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    { p = index($0, "=") }
    p && $0 !~ /^[ \t]*#/ && (limpiar(substr($0, p + 1)) == ENVIRON["nombre"] || limpiar(substr($0, 1, p - 1)) == ENVIRON["nuevo"]) { next }
    { print }' "$apodos" 2>/dev/null || true)
  mkdir -p "${apodos%/*}"
  { if [ -n "$resto" ]; then printf '%s\n' "$resto"; fi
    if [ -n "$nuevo" ]; then printf '%s = %s\n' "$nuevo" "$1"; fi; } >"$apodos"
}

"$chat" --recordar </dev/null >/dev/null 2>&1 & # para la próxima vez que se abra

while :; do
  mapfile -t lista < <(listar)
  rc=0
  salida=$(printf '%s\n' "${lista[@]%%$'\t'*}" | sed '/^$/d' |
    rofi -dmenu -i -format 'i f' -theme "$AQUI/whatsapp.rasi" -p WhatsApp -kb-custom-1 Alt+a \
      -mesg '<b>Enter</b> abrir · <b>Alt+A</b> apodo') || rc=$?
  i=${salida%% *}
  nombre=${salida#* }
  if [ "${i:--1}" -ge 0 ]; then nombre=${lista[i]#*$'\t'}; fi
  export nombre # para awk, que en -v interpretaría las \
  case $rc in
    0) break ;;
    10) if [ "${i:--1}" -ge 0 ]; then apodar "$nombre"; fi ;;
    *) exit $rc ;;
  esac
done
# Por stdin: así no queda en la lista de procesos
printf '%s' "$nombre" | env -u nombre "$chat"
