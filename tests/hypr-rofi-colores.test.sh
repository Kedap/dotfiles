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

# fila_elegida_se_lee: en cada modo, el texto elegido contrasta 4.5:1 con su fondo (caelestia y lab)
HOME="$TMP/h" matugen color hex '#7173ac' --config "$ROOT/hypr/shell/matugen/config.toml" --type scheme-tonal-spot --mode dark >/dev/null 2>&1
"$COLORES" "$TMP/h/.cache/hypr-shell/esquema.json" "$TMP/lab.rasi"
for colores in "$TMP/sub/c.rasi" "$TMP/lab.rasi"; do
  for tema in base bitwarden; do
    python3 - "$colores" "$ROOT/hypr/comun/rofi/$tema.rasi" <<'P' && ok "fila_elegida_se_lee ($tema)" || fail "fila_elegida_se_lee ($tema)"
import re, sys
c = dict(re.findall(r"([\w-]+): (#\w{6});", open(sys.argv[1]).read()))
t = dict(re.findall(r"([\w-]+): @([\w-]+);", open(sys.argv[2]).read()))
def l(h):
    v = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    v = [x / 12.92 if x <= .03928 else ((x + .055) / 1.055) ** 2.4 for x in v]
    return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]
a, b = sorted(l(c[t[k]]) for k in ("seleccion", "sobre-seleccion"))
print(f"      {(b + .05) / (a + .05):.1f}:1")
sys.exit((b + .05) / (a + .05) < 4.5)
P
  done
done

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
