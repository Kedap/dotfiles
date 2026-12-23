#!/usr/bin/env bash
# Emoji en español (emoji.tsv): lo copia y lo escribe en la ventana con foco.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

i=$(awk -F'\t' '{ printf "%s%cmeta\x1f%s\x1ficon\x1f<span font=\"Noto Color Emoji\">%s</span>\n", $2, 0, $3, $1 }' "$AQUI/emoji.tsv" |
  elegir emoji -p Emoji -show-icons) || exit $?
emoji=$(sed -n "$((i + 1))s/\t.*//p" "$AQUI/emoji.tsv")
printf %s "$emoji" | wl-copy
sleep 0.1 # que el foco vuelva a la ventana
wtype "$emoji"
