#!/usr/bin/env bash
# Bloquea la pantalla. Sin los colores generados usa el ejemplo de hyprlock:
# peor aspecto, pero siempre bloquea.
pidof hyprlock >/dev/null && exit 0
conf="$HOME/.cache/hypr-shell/hyprlock.conf"
[ -s "$conf" ] || conf=/usr/share/hypr/hyprlock.conf
exec hyprlock --config "$conf"
