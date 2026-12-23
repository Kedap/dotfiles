#!/usr/bin/env bash
# Servicios del lab y la lite. Lo llama nucleo.lua al empezar la sesión.
# Si falta un programa, avisa y sigue: la sesión arranca igual.
# HYPR_SIN_SERVICIOS=1 (pruebas): solo fondo, barra y notificaciones.
SHELL_DIR=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
cache="$HOME/.cache/hypr-shell"
fondos="$HOME/Wallpapers"
export DOTFILES="${DOTFILES:-$(cd "$SHELL_DIR/../.." && pwd)}"
[ -d "$fondos" ] || fondos="$DOTFILES/wallpapers"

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
  for agente in /usr/lib/geoclue-2.0/demos/agent /usr/libexec/geoclue-2.0/demos/agent; do
    if [ -x $agente ]; then lanzar $agente; break; fi
  done
  # La capa de teclas de la laptop; en los demás equipos no está instalado
  if command -v input-remapper-control >/dev/null; then lanzar input-remapper-control --command autoload; fi
  lanzar gammastep
  lanzar mpris-proxy
  lanzar hypridle -c "$SHELL_DIR/hypridle.conf"
fi

# La primera vez, o tras añadir una plantilla, faltan archivos que mako y la barra necesitan
for f in esquema.json esquema-bloqueo.json waybar.css mako.conf hyprlock.conf iconos.sed; do
  [ -s "$cache/$f" ] || { "$SHELL_DIR/bin/fondo.sh" '#7173ac' >/dev/null || true; break; }
done
"$SHELL_DIR/bin/isla.sh" # barra y notificaciones

if [ -d "$fondos" ]; then
  lanzar fish "$SHELL_DIR/../comun/wallpaper.fish" "$fondos" 10800 "$SHELL_DIR/bin/fondo.sh"
fi
exit 0
