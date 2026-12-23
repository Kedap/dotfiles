#!/usr/bin/env bash
# Selector de Bitwarden: rbw + rofi-rbw. Enter o clic copia la contraseña.
# El correo y el servidor van solo en la config local de rbw (ver hypr/README.md).
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)

source "$AQUI/comun.sh"
preparar_colores

# GDM puede poner el rbw de Fedora antes del cliente local que admite list --raw.
export PATH="$HOME/.local/bin:$PATH"

# Pide la contraseña maestra solo si la bóveda está bloqueada.
rbw unlock || { notify-send -a Bitwarden "Bitwarden" "La bóveda sigue bloqueada"; exit 1; }

ayuda='<b>Enter</b> copiar · <b>Alt+Enter</b> escribir todo · <b>Alt+1</b> usuario · <b>Alt+2</b> clave · <b>Alt+3</b> TOTP'
# rofi-rbw copia con wl-copy --sensitive: cliphist no lo guarda.
ROFI_REAL=$(command -v rofi || echo /usr/bin/rofi)
RIEL=$(mktemp)
trap 'rm -f "$RIEL"' EXIT
export ROFI_REAL RIEL PATH="$AQUI/filas:$PATH"
rc=0
rofi-rbw --selector rofi --typer wtype --clipboarder wl-copy \
  --prompt Bitwarden --no-help --action copy --target password --clear-after 30 --use-notify-send \
  --display-fields name_only user folder \
  --keybindings 'Alt+1:type:username,Alt+2:type:password,Alt+3:type:totp,Alt+Return:type:username:tab:password,Alt+s:sync' \
  --selector-args " -theme '$AQUI/bitwarden.rasi' -mesg '$ayuda'" || rc=$?
if [ -s "$RIEL" ]; then
  rc=$(<"$RIEL") # clic en el riel: lo sigue menu.sh
elif [ "$rc" -eq 2 ]; then
  notify-send -a Bitwarden "Bitwarden" "No se pudo abrir la lista. Revisa las versiones de rbw y rofi-rbw." || true
fi
exit "$rc"
