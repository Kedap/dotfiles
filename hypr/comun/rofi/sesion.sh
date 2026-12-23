#!/usr/bin/env bash
# Menú de sesión. Lo que cierra tus ventanas pide confirmación.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

nombres=(Bloquear Suspender Salir Reiniciar Apagar)
iconos=(󰌾 󰒲 󰍃 󰜉 󰐥)
modo="$AQUI/../../shell/bin/modo.sh"
if [ -n "${HYPR_PERFIL:-}" ]; then # caelestia trae el suyo
  nombres=(Bloquear Suspender Despierto Mochila Salir Reiniciar Apagar)
  iconos=(󰌾 󰒲 󰅶 󰸐 󰍃 󰜉 󰐥)
  if [ "$("$modo" | jq -r '.class // ""')" = despierto ]; then nombres[2]='Dejar dormir'; fi
fi
fila() { printf "%s  <span font='Google Sans Flex,Rubik 13' rise='2pt'>%s</span>\n" "$1" "$2"; }

i=$(for n in "${!nombres[@]}"; do fila "${iconos[n]}" "${nombres[n]}"; done |
  elegir sesion -p Sesión -markup-rows -theme-str "listview { lines: ${#nombres[@]}; }") || exit $?
accion=${nombres[i]}

if [[ $accion =~ ^(Salir|Reiniciar|Apagar)$ ]]; then
  seguro=$({ fila 󰜺 Cancelar; fila "${iconos[i]}" "$accion"; } |
    elegir sesion -p "¿$accion?" -markup-rows -mesg 'Se cerrarán todas tus ventanas.') || exit $?
  [ "$seguro" = 1 ] || exit 0
fi

case $accion in
  Bloquear)
    # En el lab, directo: sin hypridle, loginctl no bloquea nada
    if [ -n "${HYPR_PERFIL:-}" ]; then exec "$AQUI/../../shell/bin/bloquear.sh"; fi
    loginctl lock-session ;;
  Suspender)
    if [ -n "${HYPR_PERFIL:-}" ]; then "$modo" no; fi # Despierto no dejaría
    systemctl suspend ;;
  Despierto) "$modo" despierto ;;
  'Dejar dormir') "$modo" no ;;
  Mochila)
    if ! faltas=$("$modo" revisar); then
      seguro=$({ fila 󰜺 Cancelar; fila 󰸐 'Activar igual'; } |
        elegir sesion -p '¿Mochila?' -markup-rows -mesg "$faltas") || exit $?
      [ "$seguro" = 1 ] || exit 0
    fi
    "$modo" mochila ;;
  Salir) hyprctl dispatch 'hl.dsp.exit()' ;;
  Reiniciar) systemctl reboot ;;
  Apagar) systemctl poweroff ;;
esac
