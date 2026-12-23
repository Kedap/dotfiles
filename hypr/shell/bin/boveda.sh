#!/usr/bin/env bash
# Módulo de la barra: candado de Bitwarden.
# Uso: boveda.sh            imprime el JSON del módulo
#      boveda.sh bloquear   cierra la bóveda y refresca el candado
export PATH="$HOME/.local/bin:$PATH" # mismo rbw que el selector de Bitwarden
if [ "${1:-}" = bloquear ]; then
  rbw lock
  exec pkill -RTMIN+8 -x waybar
fi

if ! command -v rbw >/dev/null; then
  echo '{"text": ""}'
elif rbw unlocked 2>/dev/null; then
  echo '{"text": " ", "tooltip": "Bitwarden abierto: clic para bloquear", "class": "abierta"}'
else
  echo '{"text": " ", "tooltip": "Bitwarden bloqueado", "class": "cerrada"}'
fi
