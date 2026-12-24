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
ARCHIVOS=(hypr-user.lua hypr-vars.lua shell.json cli.json)

# instala_symlinks
H="$TMP/vacio"; mkdir -p "$H"
"$INSTALAR" --home "$H" >/dev/null
bien=1
for a in "${ARCHIVOS[@]}"; do
  [ "$(readlink "$(destino "$H" "$a")")" = "$ROOT/hypr/caelestia/$a" ] || bien=0
done
[ $bien = 1 ] && ok instala_symlinks || fail instala_symlinks

# especiales_como_en_el_lab: caelestia abre las mismas apps que hypr/shell/especiales.lua
abre() { jq -r ".toggles.$1 | to_entries[] | select(.value.enable) | .value.command | join(\" \")" "$ROOT/hypr/caelestia/cli.json" 2>/dev/null | xargs; }
case "$(abre communication)|$(abre music)" in
  *thunderbird*) fail "especiales_como_en_el_lab (Thunderbird solo va en la lite)" ;;
  *whatsapp.sh*'|youtube-music-desktop-app') ok especiales_como_en_el_lab ;;
  *) fail "especiales_como_en_el_lab ($(abre communication)|$(abre music))" ;;
esac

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

# deshacer_restaura: vuelve el archivo real, aunque haya un respaldo más nuevo que sea symlink
C="$H/.config/caelestia"
ln -s /no/existe "$C/shell.json.respaldo-99991231-000000"
"$INSTALAR" --deshacer --home "$H" >/dev/null
[ ! -L "$C/shell.json" ] && [ "$(cat "$C/shell.json" 2>/dev/null)" = '{"x":1}' ] && [ ! -e "$C/hypr-user.lua" ] && [ ! -L "$C/hypr-user.lua" ] &&
  ok deshacer_restaura || fail deshacer_restaura

# deshacer_no_pisa: un archivo real en el destino se queda como está
rm -f "$C/shell.json"; echo '{"nuevo":1}' >"$C/shell.json"; # rm: nunca escribir a través del enlace al repo
 echo '{"viejo":1}' >"$C/shell.json.respaldo-20200101-000000"
"$INSTALAR" --deshacer --home "$H" >/dev/null
[ "$(cat "$C/shell.json")" = '{"nuevo":1}' ] && ok deshacer_no_pisa || fail deshacer_no_pisa

exit $fails
