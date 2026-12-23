#!/usr/bin/env bash
# Calculadora: escribe una cuenta y Enter la resuelve; Enter otra vez copia el resultado.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

cuenta="" resultado=""
while :; do
  rc=0
  salida=$(if [ -n "$cuenta" ]; then
    printf '<b>%s</b>&#10;<span size="small" alpha="70%%">%s</span>\n' "$(escapar <<<"$resultado")" "$(escapar <<<"$cuenta")"
  fi | rofi -dmenu -format 'i f' -p Calculadora -markup-rows -eh 2 -theme "$AQUI/calc.rasi" \
    -mesg '<b>Enter</b> calcular · <b>Enter</b> otra vez copia el resultado') || rc=$?
  [ $rc = 0 ] || exit $rc
  texto=${salida#* }
  if [ -n "$texto" ] && [ "$texto" != "$salida" ]; then
    cuenta=$texto
    resultado=$(qalc -t -- "$cuenta" 2>&1) || true
  elif [ -n "$cuenta" ]; then
    printf %s "$resultado" | wl-copy
    exit 0
  fi
done
