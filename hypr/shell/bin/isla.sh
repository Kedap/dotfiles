#!/usr/bin/env bash
# Barra y notificaciones, con la isla de Quickshell (~110 MB más) o con mako.
# Uso: isla.sh si|no  cambia al momento y lo recuerda en este equipo
#      isla.sh        arranca lo elegido; sin elegir, isla en el lab y mako en la lite
SHELL_DIR=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
cache="$HOME/.cache/hypr-shell"
opcion="${XDG_CONFIG_HOME:-$HOME/.config}/hypr-shell/isla"
export DOTFILES="${DOTFILES:-$(cd "$SHELL_DIR/../.." && pwd)}"

lanzar() { # PROGRAMA ARGS...
  if command -v "$1" >/dev/null; then
    setsid "$@" >/dev/null 2>&1 &
  else
    echo "isla.sh: falta $1" >&2
  fi
}

case "${1:-}" in
  '') ;;
  si | no)
    sesion=${HYPRLAND_INSTANCE_SIGNATURE:?isla.sh: ejecútalo dentro de Hyprland}
    mkdir -p "${opcion%/*}" && echo "$1" >"$opcion"
    # Solo los de esta sesión: puede haber otra abierta
    for p in $(pgrep -u "$(id -u)" -x 'waybar|mako|quickshell'); do
      grep -qzxF "HYPRLAND_INSTANCE_SIGNATURE=$sesion" "/proc/$p/environ" 2>/dev/null || continue
      if [ "$(cat "/proc/$p/comm")" = quickshell ] && ! grep -qaF isla.qml "/proc/$p/cmdline"; then continue; fi # el bloqueo no se toca
      kill "$p"
    done
    sleep 0.5
    ;;
  *) echo "uso: isla.sh [si|no]" >&2; exit 2 ;;
esac

isla=$(cat "$opcion" 2>/dev/null)
if [ -z "$isla" ] && [ "${HYPR_PERFIL:-}" = lab ]; then isla=si; fi
barra=config.jsonc
if [ "$isla" = si ] && command -v "${QUICKSHELL:-quickshell}" >/dev/null; then
  lanzar quickshell -p "$SHELL_DIR/quickshell/isla.qml"
  barra=config-isla.jsonc
else
  [ "$isla" != si ] || echo "isla.sh: falta quickshell; sigo con mako" >&2
  # mako no lee el tema de iconos del sistema: el mismo del lanzador, y Adwaita de respaldo
  iconos="$HOME/.local/share/icons/Tela-dark:$HOME/.local/share/icons/Tela:/usr/share/icons/Tela-dark:/usr/share/icons/Tela:/usr/share/icons/Adwaita"
  lanzar mako --config "$cache/mako.conf" --icon-path "$iconos"
fi
lanzar waybar -c "$SHELL_DIR/waybar/$barra" -s "$cache/waybar.css"
exit 0
