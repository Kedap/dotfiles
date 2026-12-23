#!/usr/bin/env bash
# Emoji en español (emoji.tsv): lo copia y lo escribe en la ventana con foco.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

i=$(escapar <"$AQUI/emoji.tsv" |
  awk -F'\t' '{ printf "%s  <b>%s</b>&#10;<small>%s</small>\n", $1, $2, $3 }' |
  elegir emoji -p Emoji -markup-rows -eh 2) || exit $?
emoji=$(sed -n "$((i + 1))s/\t.*//p" "$AQUI/emoji.tsv")
printf %s "$emoji" | wl-copy
sleep 0.1 # que el foco vuelva a la ventana
wtype "$emoji"
