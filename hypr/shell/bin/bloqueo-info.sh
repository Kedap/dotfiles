#!/usr/bin/env bash
# Línea de estado de la pantalla de bloqueo: batería, modo y agentes. La usan
# bloqueo.qml y hyprlock. Solo cantidades: la lee cualquiera que pase.
partes=()
for b in "${BATERIAS:-/sys/class/power_supply}"/BAT*; do
  [ -r "$b/capacity" ] || continue
  icono=󰁹
  if [ "$(cat "$b/status" 2>/dev/null)" = Charging ]; then icono=󰂄; fi
  partes+=("$icono  $(cat "$b/capacity") %")
done

modo=$("$(dirname "$(readlink -f "$0")")/modo.sh" | jq -r '.class // ""')
case $modo in despierto) partes+=("󰅶   Despierto") ;; mochila) partes+=("󰸐   Mochila") ;; esac

espera=0 listo=0
while read -r s; do
  case $s in blocked) espera=$((espera + 1)) ;; done) listo=$((listo + 1)) ;; esac
done < <(tmux list-panes -a -F '#{@agent_pane_state}' 2>/dev/null)
agentes=()
[ $espera = 0 ] || agentes+=("$espera $([ $espera = 1 ] && echo espera || echo esperan)")
[ $listo = 0 ] || agentes+=("$listo $([ $listo = 1 ] && echo terminó || echo terminaron)")
[ ${#agentes[@]} = 0 ] || partes+=("󰚩   ${agentes[0]}${agentes[1]:+, ${agentes[1]}}")

linea=$(printf '%s    ' "${partes[@]}")
echo "${linea%    }"
