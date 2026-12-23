#!/usr/bin/env bash
# Bloquea la pantalla. Sin los colores generados usa el ejemplo de hyprlock:
# peor aspecto, pero siempre bloquea.
pidof hyprlock >/dev/null && exit 0

export DOTFILES="${DOTFILES:-$(cd "$(dirname "$(readlink -f "$0")")/../../.." && pwd)}" # para bloqueo-info.sh

# Con Quickshell (solo gasta memoria mientras está bloqueada). Sale con 42 solo al desbloquear: si no carga, se cae
# o lo cierran, Hyprland mantiene la pantalla cerrada y sigue hyprlock.
qs=${QUICKSHELL:-quickshell}
if [ -n "${HYPR_PERFIL:-}" ] && command -v "$qs" >/dev/null; then
  exec 9>"${XDG_RUNTIME_DIR:-/tmp}/hypr-bloqueo-${HYPRLAND_INSTANCE_SIGNATURE:-x}"
  flock -n 9 || exit 0 # ya está bloqueada
  "$qs" -p "$(dirname "$(readlink -f "$0")")/../quickshell/bloqueo.qml"
  [ $? -ne 42 ] || exit 0
fi

conf="$HOME/.cache/hypr-shell/hyprlock.conf"
if [ ! -s "$conf" ]; then
  conf=/usr/share/hypr/hyprlock.conf
  [ -s "$conf" ] || conf=/usr/share/doc/hyprlock/example.conf # Fedora
fi
# hyprlock repite una sola forma en todos los puntos: que cambie en cada bloqueo
formas=(󰝬 󰝧 󰫢 󰉊 󰠖 󰋑 󱓻)
turno="${XDG_RUNTIME_DIR:-/tmp}/hypr-bloqueo-forma"
n=$((RANDOM % ${#formas[@]}))
[ "$n" != "$(cat "$turno" 2>/dev/null)" ] || n=$(((n + 1) % ${#formas[@]})) # nunca dos veces la misma
echo "$n" >"$turno" || true
export FORMA=${formas[n]}
exec hyprlock --config "$conf"
