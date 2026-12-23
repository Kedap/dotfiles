#!/usr/bin/env bash
# Historial de cliphist: Enter pega en la ventana con foco, Alt+D borra la entrada.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

lista=$(mktemp)
trap 'rm -f "$lista"' EXIT
while :; do
  cliphist list >"$lista"
  rc=0
  i=$(cut -f2- "$lista" | elegir portapapeles -p Portapapeles -kb-custom-1 Alt+d \
    -mesg '<b>Enter</b> pegar · <b>Alt+D</b> borrar') || rc=$?
  case $rc in
    0) break ;;
    10) sed -n "$((i + 1))p" "$lista" | cliphist delete ;;
    *) exit $rc ;;
  esac
done

sed -n "$((i + 1))p" "$lista" | cliphist decode | wl-copy
sleep 0.15 # que el foco vuelva a la ventana
# En las terminales Ctrl+V es otra cosa
case $(hyprctl activewindow -j | jq -r '.class // ""') in
  kitty | foot | Alacritty | com.mitchellh.ghostty) wtype -M ctrl -M shift v ;;
  *) wtype -M ctrl v ;;
esac
