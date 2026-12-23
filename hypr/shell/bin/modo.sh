#!/usr/bin/env bash
# Modos de energía del lab y la lite, y su módulo en la barra.
# Uso: modo.sh             imprime el JSON del módulo; sin modo, la barra lo oculta
#      modo.sh despierto   ni apaga la pantalla, ni bloquea sola, ni suspende
#      modo.sh mochila     bloquea y sigue trabajando con la tapa cerrada; termina al desbloquear
#      modo.sh revisar     prueba lo que Mochila necesita y dice qué falta
#      modo.sh no          vuelve a lo normal
# Terminan solos al cerrar la sesión: systemd-inhibit vive mientras viva Hyprland.
yo=$(readlink -f "$0")
aqui=$(dirname "$yo")
agente="$aqui/../../../home/.local/bin/tmux-agent"
run=${XDG_RUNTIME_DIR:-/tmp}
sesion=${HYPRLAND_INSTANCE_SIGNATURE:-}
estado="$run/hypr-modo-$sesion"
read -r pid modo 2>/dev/null <"$estado"

activo() { [ -n "$pid" ] && grep -qz systemd-inhibit "/proc/$pid/cmdline" 2>/dev/null; } # el PID pudo reutilizarse
apagar() { if activo; then kill -- "-$pid"; fi; rm -f "$estado"; }
barra() { pkill -RTMIN+9 -x waybar; }

encender() { # NOMBRE QUÉ ORDEN...
  local nombre=$1 que=$2; shift 2
  apagar
  # setsid: pid = grupo, y al apagarlo se va también la orden que espera
  setsid systemd-inhibit --what="$que" --who="${nombre^}" --why='Encendido a mano' "$@" </dev/null >/dev/null 2>&1 &
  pid=$!
  sleep 0.3
  if ! activo; then
    notify-send "No se pudo activar ${nombre^}" 'systemd no lo permitió.'
    barra
    return 1
  fi
  echo "$pid $nombre" >"$estado"
  barra
}

bateria() { # imprime el porcentaje solo si se está gastando
  local b
  for b in "${BATERIAS:-/sys/class/power_supply}"/BAT*; do
    if [ "$(cat "$b/status" 2>/dev/null)" = Discharging ]; then cat "$b/capacity"; return; fi
  done
}
grados() { # del procesador (Intel o AMD)
  local h t
  for h in "${SENSORES:-/sys/class/hwmon}"/hwmon*; do
    case $(cat "$h/name" 2>/dev/null) in
      coretemp | k10temp) if read -r t 2>/dev/null <"$h/temp1_input"; then echo $((t / 1000)); return; fi ;;
    esac
  done
}
telefono() { "$agente" push "$1"; }
energia() { # sin argumento, imprime el perfil actual
  local d=(org.freedesktop.UPower.PowerProfiles /org/freedesktop/UPower/PowerProfiles org.freedesktop.UPower.PowerProfiles ActiveProfile)
  if [ -n "${1:-}" ]; then busctl --system set-property "${d[@]}" s "$1" 2>/dev/null
  else busctl --system get-property "${d[@]}" 2>/dev/null | cut -d'"' -f2; fi
}

vigilar() { # corre dentro del modo, hasta desbloquear o cerrar la sesión
  local hyprland=$1 antes b t avisado='' caliente='' cerrada=''
  antes=$(energia)
  trap 'exit 0' TERM
  # Otro modo pudo ocupar ya el archivo: solo se borra el propio
  trap '[ -z "$antes" ] || energia "$antes"; if [ "$(cut -d" " -f1 "$estado" 2>/dev/null)" = "$(ps -o pgid= $$ | tr -d " ")" ]; then rm -f "$estado"; fi; barra' EXIT
  [ -z "$antes" ] || energia power-saver
  while sleep "${MOCHILA_CADA:-5}" && kill -0 "$hyprland" 2>/dev/null; do
    case $(hyprctl locked) in # al empezar, la pantalla todavía se está bloqueando
      true) cerrada=1 ;;
      false) [ -z "$cerrada" ] || exit 0 ;;
    esac
    b=$(bateria)
    if [ -z "$b" ]; then avisado=''
    elif [ "$b" -le 10 ]; then telefono "Batería al $b %: me suspendo"; suspender
    elif [ "$b" -le 20 ] && [ -z "$avisado" ]; then telefono "Batería al $b %"; avisado=1; fi
    # ponytail: umbral fijo; ajústalo con MOCHILA_TEMP tras medir en la laptop
    t=$(grados)
    if [ "${t:-0}" -lt "${MOCHILA_TEMP:-85}" ]; then caliente=''
    elif [ -z "$caliente" ]; then caliente=$SECONDS
    elif [ $((SECONDS - caliente)) -ge "${MOCHILA_CALOR:-120}" ]; then telefono "Demasiado caliente ($t °C): me suspendo"; suspender; fi
  done
}
suspender() { setsid -f "$yo" _suspender; sleep 5; } # fuera del modo: al apagarlo se cierra este proceso

hyprland=$(head -n1 "$run/hypr/$sesion/hyprland.lock" 2>/dev/null)
case "${1:-}" in
  despierto | mochila) [ -n "$hyprland" ] || { echo "modo.sh: ejecútalo dentro de Hyprland" >&2; exit 1; } ;;
esac

case "${1:-}" in
  '')
    if activo; then
      printf '{"text": " ", "tooltip": "%s: clic para apagarlo", "class": "%s"}\n' "${modo^}" "$modo"
    else
      echo '{"text": ""}'
    fi
    ;;
  despierto) encender despierto idle:sleep tail --pid="$hyprland" -f /dev/null ;;
  mochila)
    # handle-lid-switch: logind no hace caso de "sleep" al cerrar la tapa
    encender mochila sleep:handle-lid-switch "$yo" _vigilar "$hyprland" || exit 1
    setsid "$aqui/bloquear.sh" >/dev/null 2>&1 &
    for _ in {1..25}; do
      if [ "$(hyprctl locked)" = true ]; then
        sleep 1
        hyprctl dispatch 'hl.dsp.dpms({ action = "off" })' >/dev/null
        exit 0
      fi
      sleep 0.2
    done
    read -r pid modo 2>/dev/null <"$estado"
    apagar
    barra
    notify-send -u critical 'Mochila no se activó' 'La pantalla no se bloqueó.'
    exit 1
    ;;
  revisar)
    faltas=()
    tailscale status --json 2>/dev/null | jq -e '.BackendState == "Running"' >/dev/null || faltas+=('Tailscale no está conectado.')
    systemctl is-active --quiet sshd || systemctl is-active --quiet sshd.socket ||
      tailscale debug prefs 2>/dev/null | jq -e .RunSSH >/dev/null || faltas+=('SSH no acepta conexiones (sshd apagado).')
    telefono 'Mochila: aviso de prueba' || faltas+=('No llegó el aviso de prueba al teléfono (ntfy).')
    b=$(bateria)
    if [ -n "$b" ] && [ "$b" -lt 40 ]; then faltas+=("Queda poca batería: $b %."); fi
    [ ${#faltas[@]} = 0 ] || { printf '%s\n' "${faltas[@]}"; exit 1; }
    ;;
  no) apagar; barra ;;
  _vigilar) vigilar "$2" ;;
  _suspender) apagar; barra; sleep 1; systemctl suspend ;;
  *) echo "uso: modo.sh [despierto|mochila|revisar|no]" >&2; exit 2 ;;
esac
