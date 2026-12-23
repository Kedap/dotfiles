#!/usr/bin/env bash
# Abre un modo de rofi y sigue los clics del riel hasta que uno termina.
# Uso: menu.sh apps|proyectos|calc|emoji|bitwarden|portapapeles|sesion|notificaciones
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
riel=(apps proyectos calc emoji bitwarden portapapeles) # mismo orden que base.rasi

modo=${1:-}
while :; do
  case "$modo" in
    apps) script=apps.py ;;
    proyectos | calc | emoji | bitwarden | portapapeles | sesion | notificaciones) script=$modo.sh ;;
    *) echo "menu.sh: modo desconocido: $modo" >&2; exit 2 ;;
  esac
  "$AQUI/$script"
  rc=$?
  if [ $rc -lt 20 ] || [ $rc -gt 25 ]; then exit $rc; fi
  modo=${riel[rc - 20]}
done
