#!/usr/bin/env bash
# Convierte el scheme.json de caelestia en variables de color para rofi.
# Uso: colores.sh ENTRADA.json SALIDA.rasi
set -euo pipefail
entrada=$1 salida=$2
[ -r "$entrada" ] || { echo "colores.sh: no se puede leer $entrada" >&2; exit 1; }

mkdir -p "$(dirname "$salida")"
tmp=$(mktemp "$salida.XXXXXX")
trap 'rm -f "$tmp"' EXIT

jq -r '
  .colours as $c
  | "* {",
    # los esquemas viejos de caelestia no traen este, y su contenedor es claro
    "    on-tertiary-container: #\($c.onTertiaryContainer // $c.surface);",
    ("primary onPrimary primaryContainer onPrimaryContainer secondary
      tertiary onTertiary tertiaryContainer surface surfaceContainer
      surfaceContainerHigh surfaceContainerHighest onSurface
      onSurfaceVariant outline outlineVariant"
     | [scan("\\S+")][]
     | . as $k
     | ($c[$k] // error("falta el color \($k)"))
     | "    \($k | gsub("(?<m>[A-Z])"; "-\(.m | ascii_downcase)")): #\(.);"),
    "}"
' "$entrada" >"$tmp"
mv "$tmp" "$salida"
