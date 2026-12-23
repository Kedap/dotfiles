#!/usr/bin/env bash
# Enlaza la config de usuario de caelestia desde el repo.
# Uso: instalar.sh [--deshacer] [--home DIR]
# Un archivo real en el destino se respalda como <archivo>.respaldo-FECHA.
# --deshacer quita los enlaces y restaura el respaldo real más reciente.
set -euo pipefail
REPO=$(cd "$(dirname "$0")" && pwd)
HOME_DIR=$HOME
deshacer=
while [ $# -gt 0 ]; do
  case "$1" in
    --home) HOME_DIR=$2; shift 2 ;;
    --deshacer) deshacer=1; shift ;;
    *) echo "instalar.sh: opción desconocida: $1" >&2; exit 2 ;;
  esac
done

DEST="$HOME_DIR/.config/caelestia"
mkdir -p "$DEST"
for a in hypr-user.lua hypr-vars.lua shell.json cli.json; do
  origen="$REPO/$a"
  destino="$DEST/$a"
  enlazado=
  [ "$(readlink "$destino" 2>/dev/null)" = "$origen" ] && enlazado=1

  if [ -n "$deshacer" ]; then
    [ -n "$enlazado" ] || continue
    rm "$destino"
    respaldo=
    for r in "$destino".respaldo-*; do # orden por fecha: gana el último
      if [ -f "$r" ] && [ ! -L "$r" ]; then respaldo=$r; fi
    done
    if [ -n "$respaldo" ]; then mv "$respaldo" "$destino"; echo "restaurado: $destino"
    else echo "quitado: $destino (sin respaldo)"; fi
    continue
  fi

  [ -n "$enlazado" ] && continue
  if [ -e "$destino" ] || [ -L "$destino" ]; then
    mv "$destino" "$destino.respaldo-$(date +%Y%m%d-%H%M%S)"
  fi
  ln -s "$origen" "$destino"
  echo "enlazado: $destino"
done
