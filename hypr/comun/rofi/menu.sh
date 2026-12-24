#!/usr/bin/env bash
# Abre un modo de rofi y sigue los cambios de modo (riel o teclado) hasta que uno termina.
# Uso: menu.sh apps|proyectos|calc|emoji|bitwarden|portapapeles|sesion|notificaciones|captura|media|whatsapp|agenda
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
riel=(apps proyectos calc emoji bitwarden portapapeles) # mismo orden que base.rasi

modo=${1:-}
while :; do
  case "$modo" in
    apps | proyectos | calc | emoji | bitwarden | portapapeles | sesion | notificaciones | captura | media | whatsapp | agenda) ;;
    *) echo "menu.sh: modo desconocido: $modo" >&2; exit 2 ;;
  esac
  "$AQUI/$modo.sh"
  rc=$?
  # Desde un atajo nadie ve los errores de rofi (65) ni de los guiones (126, 127)
  if [ $rc -ge 64 ] && [ $rc -lt 128 ]; then notify-send -u critical "No se pudo abrir el menú" "$modo terminó con el error $rc" || true; fi
  if [ $rc -lt 20 ] || [ $rc -gt 27 ]; then exit $rc; fi
  if [ $rc -le 25 ]; then modo=${riel[rc - 20]}; continue; fi
  # Ctrl+Tab y Ctrl+Shift+Tab; desde un modo fuera del riel se entra por la punta
  lugar=-1; [ $rc = 26 ] || lugar=${#riel[@]}
  for i in "${!riel[@]}"; do if [ "${riel[i]}" = "$modo" ]; then lugar=$i; fi; done
  if [ $rc = 26 ]; then lugar=$((lugar + 1)); else lugar=$((lugar - 1)); fi
  modo=${riel[(lugar + ${#riel[@]}) % ${#riel[@]}]}
done
