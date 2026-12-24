#!/usr/bin/env bash
# Lanzador de apps.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

lista=$(mktemp)
trap 'rm -f "$lista"' EXIT
"$AQUI/apps.py" >"$lista"
i=$(cut -f2- "$lista" | elegir apps -p Apps -show-icons -icon-theme Tela-dark -markup-rows -eh 2 -sort) || exit $?
"$AQUI/apps.py" --abrir "$(sed -n "$((i + 1))s/\t.*//p" "$lista")"
