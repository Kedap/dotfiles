#!/usr/bin/env bash
# Panel multimedia: carátula, canción y controles. Sigue abierto hasta Escape.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores
portadas="$HOME/.cache/hypr-rofi/portada"
acciones=(previous play-pause next)

dato() { playerctl metadata --format "{{$1}}" 2>/dev/null || true; }

# Imprime la ruta local de la carátula, si hay
portada() {
  local url destino
  url=$(dato mpris:artUrl)
  [ -n "$url" ] || return 0
  destino="$portadas/$(sha1sum <<<"$url" | cut -c1-40)"
  if [ ! -s "$destino" ]; then
    rm -rf "$portadas"; mkdir -p "$portadas" # solo se guarda la última
    case "$url" in
      file://* | http://* | https://*) curl -sfL --max-time 3 --max-filesize 10M -o "$destino" "$url" || return 0 ;;
      *) return 0 ;;
    esac
    # rofi repite la que no es cuadrada
    if magick "$destino[0]" -resize 240x240^ -gravity center -extent 240x240 "png:$destino.tmp" 2>/dev/null; then mv "$destino.tmp" "$destino"; fi
  fi
  echo "$destino"
}

boton=1
while :; do
  if ! estado=$(playerctl status 2>/dev/null); then
    notify-send "Multimedia" "No hay nada en reproducción"
    exit 0
  fi
  if [ "$estado" = Playing ]; then pausa=󰏤; else pausa=󰐊; fi
  imagen=$(portada)
  tema=(); [ -z "$imagen" ] || tema=(-theme-str "portada { background-image: url(\"$imagen\", both); }")
  rc=0
  i=$(printf '%s\n' 󰒮 $pausa 󰒭 | elegir media -p Multimedia -selected-row $boton "${tema[@]}" \
    -mesg "<b>$(dato title | escapar)</b>&#10;$(dato artist | escapar)") || rc=$?
  [ $rc = 0 ] || exit $rc
  boton=$i
  playerctl "${acciones[i]}" || true
  sleep 0.3 # el reproductor tarda en anunciar la canción nueva
done
