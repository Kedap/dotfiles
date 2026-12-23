#!/usr/bin/env bash
# Pruebas de hypr/comun/rofi/colores.sh (scheme.json de caelestia → rasi).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
COLORES="$ROOT/hypr/comun/rofi/colores.sh"
FIXTURE="$ROOT/tests/fixtures/caelestia-scheme.json"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fails=0
ok() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

# genera_colores
"$COLORES" "$FIXTURE" "$TMP/sub/c.rasi"
bien=1
for linea in 'primary: #bfc1ff;' 'tertiary: #f4b2e2;' 'surface-container: #1f1f23;' 'on-primary-container: #000028;'; do
  grep -qE "^ *$linea$" "$TMP/sub/c.rasi" 2>/dev/null || { bien=0; echo "      falta: $linea"; }
done
[ $bien = 1 ] && ok genera_colores || fail genera_colores

# falla_sin_entrada: sale con error y no deja una salida a medias
"$COLORES" "$TMP/no-existe.json" "$TMP/x.rasi" 2>"$TMP/err"
rc=$?
if [ $rc = 1 ] && [ -s "$TMP/err" ] && [ ! -e "$TMP/x.rasi" ]; then ok falla_sin_entrada; else fail "falla_sin_entrada (rc=$rc)"; fi

# falla_clave_ausente: un esquema incompleto no pisa los colores buenos
echo '{"colours":{"primary":"ffffff"}}' >"$TMP/malo.json"
cp "$TMP/sub/c.rasi" "$TMP/previo.rasi" 2>/dev/null
"$COLORES" "$TMP/malo.json" "$TMP/sub/c.rasi" 2>/dev/null
rc=$?
if [ $rc != 0 ] && [ -s "$TMP/previo.rasi" ] && cmp -s "$TMP/previo.rasi" "$TMP/sub/c.rasi"; then ok falla_clave_ausente; else fail "falla_clave_ausente (rc=$rc)"; fi

exit $fails
