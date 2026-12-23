#!/usr/bin/env bash
# Lanzador de apps.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

lista=$(mktemp)
trap 'rm -f "$lista"' EXIT
"$AQUI/apps.py" >"$lista"
salida=$(cut -f2- "$lista" | rofi -dmenu -i -format 'i f' -theme "$AQUI/apps.rasi" \
  -p Apps -show-icons -icon-theme Tela-dark -markup-rows -eh 2 -sort) || exit $?
i=${salida%% *}
filtro=${salida#* }
if [[ "$filtro" == '>'* ]]; then
  # El nombre viaja por stdin, fuera del historial de apps y la lista de procesos.
  printf '%s' "${filtro#>}" | "$AQUI/../../shell/bin/chat-whatsapp.py"
  exit
fi
[[ "$i" =~ ^[0-9]+$ ]] || exit 1
"$AQUI/apps.py" --abrir "$(sed -n "$((i + 1))s/\t.*//p" "$lista")"
