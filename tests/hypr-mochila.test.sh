#!/usr/bin/env bash
# Pruebas del modo Mochila. Todo lo que toca el equipo (bloqueo, energía, red) es falso.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
MODO="$ROOT/hypr/shell/bin/modo.sh"
TMP=$(mktemp -d)
export TMP
trap 'kill $(jobs -p) 2>/dev/null; rm -rf "$TMP"' EXIT
exec </dev/null

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
falso() { printf '#!/bin/bash\n%s\n' "$2" >"$TMP/bin/$1"; chmod +x "$TMP/bin/$1"; }
mkdir -p "$TMP"/{bin,run/hypr/s,bat/BAT1,hw/hwmon0,config/tmux-agent,home}
falso systemd-inhibit 'echo "inhibe $1" >>"$TMP/log"; while [ "${1#--}" != "$1" ]; do shift; done; "$@"'
falso hyprctl 'case $1 in locked) cat "$TMP/locked" ;; dispatch) echo "$*" >>"$TMP/log" ;; esac'
falso hyprlock '[ -n "$SIN_BLOQUEO" ] || echo true >"$TMP/locked"'
falso pidof 'exit 1'
falso systemctl 'case $1 in is-active) [ -z "$SIN_SSH" ] ;; *) echo "systemctl $*" >>"$TMP/log" ;; esac'
falso tailscale '[ "$1" = status ] && echo "{\"BackendState\": \"${TS:-Running}\"}" || echo "{\"RunSSH\": false}"'
falso busctl 'case $* in *get-property*) echo "s \"balanced\"" ;; *) echo "perfil ${*: -1}" >>"$TMP/log" ;; esac'
falso curl 'echo "push ${*: -1}" >>"$TMP/log"; exit ${CURL_RC:-0}'
falso notify-send 'echo "aviso $1" >>"$TMP/log"'
falso pkill ':'
: >"$TMP/config/tmux-agent/ntfy.curl"; echo coretemp >"$TMP/hw/hwmon0/name"
sleep 100 & echo $! >"$TMP/run/hypr/s/hyprland.lock"
pon() { echo "$1" >"$TMP/bat/BAT1/capacity"; echo "$2" >"$TMP/bat/BAT1/status"; echo "$3" >"$TMP/hw/hwmon0/temp1_input"; }
modo() {
  HOME="$TMP/home" XDG_RUNTIME_DIR="$TMP/run" XDG_CONFIG_HOME="$TMP/config" XDG_CACHE_HOME="$TMP/home" HYPRLAND_INSTANCE_SIGNATURE=s \
    HYPR_PERFIL=lite QUICKSHELL=no-existe BATERIAS="$TMP/bat" SENSORES="$TMP/hw" MOCHILA_CADA=.2 MOCHILA_CALOR=2 PATH="$TMP/bin:$PATH" "$MODO" "$@"
}
clase() { modo | jq -r '.class // "-"'; }
nuevo() { modo no; sleep .3; : >"$TMP/log"; echo false >"$TMP/locked"; pon 80 Discharging 50000; }
veces() { grep -c -- "$1" "$TMP/log"; }

nuevo; es revisar_todo_bien "0 " "$(o=$(modo revisar); echo "$? $o")"
es revisar_manda_aviso 1 "$(veces '^push')"
es revisar_sin_red "1" "$(TS=Stopped modo revisar | grep -c Tailscale)"
es revisar_sin_ssh "1" "$(SIN_SSH=1 modo revisar | grep -c SSH)"
es revisar_sin_telefono "1" "$(CURL_RC=22 modo revisar | grep -c teléfono)"
pon 25 Discharging 50000; es revisar_poca_bateria "1" "$(modo revisar | grep -c '25 %')"
rm -r "$TMP/bat/BAT1"; es revisar_sin_bateria "0 " "$(o=$(modo revisar); echo "$? $o")"; mkdir "$TMP/bat/BAT1"

nuevo; modo mochila
es mochila_encendida "mochila true" "$(clase) $(cat "$TMP/locked")"
es mochila_inhibe_tapa 1 "$(veces 'inhibe --what=sleep:handle-lid-switch$')"
es mochila_apaga_pantalla 1 "$(veces 'dpms.*off')"
sleep .5; es mochila_ahorra "perfil power-saver" "$(grep ^perfil "$TMP/log")"
echo false >"$TMP/locked"; sleep .8
es desbloquear_la_termina "- perfil balanced" "$(clase) $(grep ^perfil "$TMP/log" | tail -1)"

nuevo; modo mochila; modo despierto; sleep .6
es cambiar_a_despierto "despierto" "$(clase)"

nuevo; SIN_BLOQUEO=1 modo mochila 2>/dev/null
es sin_bloqueo_no_hay_mochila "- 1" "$(clase) $(veces '^aviso')"

nuevo; modo mochila; : >"$TMP/log"; pon 20 Discharging 50000; sleep 1
es avisa_una_vez_al_20 "mochila 1" "$(clase) $(veces '^push.*20 %')"
pon 10 Discharging 50000; sleep 2.5
es suspende_al_10 "- 1 1" "$(clase) $(veces '^push.*10 %') $(veces '^systemctl suspend')"

nuevo; modo mochila; pon 5 Charging 50000; sleep 1
es cargando_no_suspende "mochila 0" "$(clase) $(veces '^systemctl suspend')"
pon 80 Discharging 95000; sleep .3; pon 80 Discharging 50000; sleep 1.2
es pico_de_calor_no_suspende 0 "$(veces '^systemctl suspend')"
pon 80 Discharging 95000; sleep 4
es calor_sostenido_suspende "- 1 1" "$(clase) $(veces '^push.*95 °C') $(veces '^systemctl suspend')"
exit $fails
