#!/usr/bin/env bash
# Modo de energía del lab y la lite, y su módulo en la barra.
# Uso: modo.sh             imprime el JSON del módulo; sin modo, la barra lo oculta
#      modo.sh despierto   ni apaga la pantalla, ni bloquea sola, ni suspende
#      modo.sh no          vuelve a lo normal
# Termina solo al cerrar la sesión: systemd-inhibit vive mientras viva Hyprland.
run=${XDG_RUNTIME_DIR:-/tmp}
sesion=${HYPRLAND_INSTANCE_SIGNATURE:-}
estado="$run/hypr-modo-$sesion"
read -r pid modo 2>/dev/null <"$estado"

activo() { [ -n "$pid" ] && grep -qz systemd-inhibit "/proc/$pid/cmdline" 2>/dev/null; } # el PID pudo reutilizarse
apagar() { if activo; then kill -- "-$pid"; fi; rm -f "$estado"; }
barra() { pkill -RTMIN+9 -x waybar; }

case "${1:-}" in
  '')
    if activo; then
      printf '{"text": " ", "tooltip": "%s: clic para apagarlo", "class": "%s"}\n' "${modo^}" "$modo"
    else
      echo '{"text": ""}'
    fi
    ;;
  despierto)
    hyprland=$(head -n1 "$run/hypr/$sesion/hyprland.lock" 2>/dev/null)
    [ -n "$hyprland" ] || { echo "modo.sh: ejecútalo dentro de Hyprland" >&2; exit 1; }
    apagar
    # setsid: pid = grupo, y al apagarlo se va también la orden que espera
    setsid systemd-inhibit --what=idle:sleep --who=Despierto --why='Encendido a mano' \
      tail --pid="$hyprland" -f /dev/null </dev/null >/dev/null 2>&1 &
    pid=$!
    sleep 0.3
    if activo; then echo "$pid $1" >"$estado"; else notify-send 'No se pudo activar Despierto' 'systemd no lo permitió.'; fi
    barra
    ;;
  no) apagar; barra ;;
  *) echo "uso: modo.sh [despierto|no]" >&2; exit 2 ;;
esac
