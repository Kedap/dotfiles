#!/usr/bin/env bash
# Menú de sesión. Lo que cierra tus ventanas pide confirmación.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

nombres=(Bloquear Suspender Salir Reiniciar Apagar)
iconos=(󰌾 󰒲 󰍃 󰜉 󰐥)
fila() { printf "%s  <span font='Google Sans Flex,Rubik 12'>%s</span>\n" "$1" "$2"; }

i=$(for n in "${!nombres[@]}"; do fila "${iconos[n]}" "${nombres[n]}"; done |
  elegir sesion -p Sesión -markup-rows) || exit $?
accion=${nombres[i]}

if [ "$i" -ge 2 ]; then
  seguro=$({ fila 󰜺 Cancelar; fila "${iconos[i]}" "$accion"; } |
    elegir sesion -p "¿$accion?" -markup-rows -mesg 'Se cerrarán todas tus ventanas.') || exit $?
  [ "$seguro" = 1 ] || exit 0
fi

case $accion in
  Bloquear)
    # En el lab, directo: sin hypridle, loginctl no bloquea nada
    if [ -n "${HYPR_PERFIL:-}" ]; then exec "$AQUI/../../shell/bin/bloquear.sh"; fi
    loginctl lock-session ;;
  Suspender) systemctl suspend ;;
  Salir) hyprctl dispatch 'hl.dsp.exit()' ;;
  Reiniciar) systemctl reboot ;;
  Apagar) systemctl poweroff ;;
esac
