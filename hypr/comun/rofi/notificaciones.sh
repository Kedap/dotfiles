#!/usr/bin/env bash
# Historial de notificaciones de mako (lab y lite; caelestia tiene su panel).
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

if ! historial=$(makoctl history -j 2>/dev/null); then
  notify-send "Notificaciones" "El historial solo está en el lab (mako no está en marcha)"
  exit 0
fi
rc=0
jq -r '.[] | [.summary, ([.app_name, .body] | map(select(. != null and . != "")) | join(" · "))]
  | map(gsub("\\s+"; " ") | @html) | "<b>\(.[0])</b>&#10;<span size=\"small\" alpha=\"70%\">\(.[1])</span>"' <<<"$historial" |
  elegir notificaciones -p Notificaciones -markup-rows -eh 2 >/dev/null || rc=$?
exit $rc
