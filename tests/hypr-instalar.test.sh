#!/usr/bin/env bash
# Pruebas de hypr/caelestia/instalar.sh con un HOME temporal.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
INSTALAR="$ROOT/hypr/caelestia/instalar.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fails=0
ok() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
destino() { echo "$1/.config/caelestia/$2"; }
ARCHIVOS=(hypr-user.lua hypr-vars.lua shell.json)

# instala_symlinks
H="$TMP/vacio"; mkdir -p "$H"
"$INSTALAR" --home "$H" >/dev/null
bien=1
for a in "${ARCHIVOS[@]}"; do
  [ "$(readlink "$(destino "$H" "$a")")" = "$ROOT/hypr/caelestia/$a" ] || bien=0
done
[ $bien = 1 ] && ok instala_symlinks || fail instala_symlinks

# respalda_archivo_real
H="$TMP/real"; mkdir -p "$H/.config/caelestia"
echo '{"x":1}' >"$(destino "$H" shell.json)"
"$INSTALAR" --home "$H" >/dev/null
resp=$(ls "$H/.config/caelestia/"shell.json.respaldo-* 2>/dev/null | head -1)
if [ -n "$resp" ] && [ "$(cat "$resp")" = '{"x":1}' ] && [ -L "$(destino "$H" shell.json)" ]; then
  ok respalda_archivo_real
else
  fail respalda_archivo_real
fi

# idempotente
antes=$(ls "$H/.config/caelestia/" | grep -c respaldo)
"$INSTALAR" --home "$H" >/dev/null
despues=$(ls "$H/.config/caelestia/" | grep -c respaldo)
[ "$antes" = "$despues" ] && ok idempotente || fail "idempotente ($antes → $despues)"

exit $fails
