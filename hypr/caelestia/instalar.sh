#!/usr/bin/env bash
# Enlaza la config de usuario de caelestia desde el repo.
# Uso: instalar.sh [--home DIR]
# Un archivo real en el destino se respalda como <archivo>.respaldo-FECHA.
set -euo pipefail
REPO=$(cd "$(dirname "$0")" && pwd)
HOME_DIR=$HOME
[ "${1:-}" = "--home" ] && HOME_DIR=$2

DEST="$HOME_DIR/.config/caelestia"
mkdir -p "$DEST"
for a in hypr-user.lua hypr-vars.lua shell.json; do
  origen="$REPO/$a"
  destino="$DEST/$a"
  [ "$(readlink "$destino" 2>/dev/null)" = "$origen" ] && continue
  if [ -e "$destino" ] || [ -L "$destino" ]; then
    mv "$destino" "$destino.respaldo-$(date +%Y%m%d-%H%M%S)"
  fi
  ln -s "$origen" "$destino"
  echo "enlazado: $destino"
done
