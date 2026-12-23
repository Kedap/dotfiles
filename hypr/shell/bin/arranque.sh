#!/usr/bin/env bash
# Servicios del lab y la lite. Lo llama nucleo.lua al empezar la sesión.
# Si falta un programa, avisa y sigue: la sesión arranca igual.
# HYPR_SIN_SERVICIOS=1 (pruebas): solo fondo, barra y notificaciones.
SHELL_DIR=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
cache="$HOME/.cache/hypr-shell"
fondos="$HOME/Wallpapers"
export DOTFILES="${DOTFILES:-$(cd "$SHELL_DIR/../.." && pwd)}"

lanzar() { # PROGRAMA ARGS...
  if command -v "$1" >/dev/null; then
    setsid "$@" >/dev/null 2>&1 &
  else
    echo "arranque.sh: falta $1" >&2
  fi
}

if [ -z "${HYPR_SIN_SERVICIOS:-}" ]; then
  lanzar gnome-keyring-daemon --start --components=secrets
  for agente in /usr/lib/hyprpolkitagent/hyprpolkitagent /usr/libexec/hyprpolkitagent; do
    if [ -x $agente ]; then lanzar $agente; break; fi
  done
  lanzar wl-paste --type text --watch cliphist store
  lanzar wl-paste --type image --watch cliphist store
  if [ -x /usr/lib/geoclue-2.0/demos/agent ]; then lanzar /usr/lib/geoclue-2.0/demos/agent; fi
  lanzar gammastep
  lanzar mpris-proxy
  lanzar hypridle -c "$SHELL_DIR/hypridle.conf"
fi

# La primera vez, o tras añadir una plantilla, faltan archivos que mako y la barra necesitan
for f in esquema.json waybar.css mako.conf hyprlock.conf iconos.sed; do
  [ -s "$cache/$f" ] || { "$SHELL_DIR/bin/fondo.sh" '#7173ac' >/dev/null || true; break; }
done
# mako no lee el tema de iconos del sistema: el mismo del lanzador, y Adwaita de respaldo
iconos="$HOME/.local/share/icons/Tela-dark:$HOME/.local/share/icons/Tela:/usr/share/icons/Tela-dark:/usr/share/icons/Tela:/usr/share/icons/Adwaita"
# En el lab, la isla (Quickshell) es el reloj y las notificaciones; si no se puede, mako
barra=config.jsonc
if [ "${HYPR_PERFIL:-}" = lab ] && command -v "${QUICKSHELL:-quickshell}" >/dev/null; then
  lanzar quickshell -p "$SHELL_DIR/quickshell/isla.qml"
  barra=config-lab.jsonc
else
  lanzar mako --config "$cache/mako.conf" --icon-path "$iconos"
fi
lanzar waybar -c "$SHELL_DIR/waybar/$barra" -s "$cache/waybar.css"

if [ -d "$fondos" ]; then
  lanzar fish "$SHELL_DIR/../comun/wallpaper.fish" "$fondos" 10800 "$SHELL_DIR/bin/fondo.sh"
fi
exit 0
