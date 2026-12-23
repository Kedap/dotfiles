#!/usr/bin/env bash
# Pruebas de hypr/comun/rofi/bitwarden.sh (con rbw y rofi-rbw simulados).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BW="$ROOT/hypr/comun/rofi/bitwarden.sh"
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
ok() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

mkdir -p "$TMP/bin" "$TMP/home/.local/state/caelestia"
cp "$ROOT/tests/fixtures/caelestia-scheme.json" "$TMP/home/.local/state/caelestia/scheme.json"
printf '#!/bin/sh\n[ "$1" = unlock ] && exit "$RBW_RC"\nexit 0\n' >"$TMP/bin/rbw"
printf '#!/bin/sh\nprintf "%%s\\n" "$@" >"$TMP/rofi-rbw.log"\n' >"$TMP/bin/rofi-rbw"
printf '#!/bin/sh\necho "$*" >"$TMP/notify.log"\n' >"$TMP/bin/notify-send"
chmod +x "$TMP/bin/"*
correr() { rm -f "$TMP"/*.log; HOME="$TMP/home" PATH="$TMP/bin:$PATH" RBW_RC=$1 "$BW" 2>/dev/null; }

# desbloqueada: abre el selector y borra lo copiado a los 30 s
correr 0
if grep -qxF -- '30' "$TMP/rofi-rbw.log" 2>/dev/null && grep -qxF -- '--clear-after' "$TMP/rofi-rbw.log" &&
  grep -qF 'Alt+Return:type:username:tab:password' "$TMP/rofi-rbw.log"; then ok desbloqueada_abre; else fail desbloqueada_abre; fi
# Enter o clic: copiar la contraseña, nunca escribirla en la ventana con foco
args=$(tr '\n' ' ' <"$TMP/rofi-rbw.log")
[[ "$args" == *'--action copy --target password '* ]] && ok por_defecto_copia || fail por_defecto_copia
[ -s "$TMP/home/.cache/hypr-rofi/colores.rasi" ] && ok genera_colores || fail genera_colores

# no se desbloquea (cancelado o sin red): avisa y no abre nada
correr 1
[ ! -e "$TMP/rofi-rbw.log" ] && [ -s "$TMP/notify.log" ] && ok bloqueada_avisa || fail bloqueada_avisa

# filas/rofi: escapa el markup y pasa cada entrada a dos líneas
printf '#!/bin/sh\ncat >"$TMP/filas"\nprintf "%%s\\n" "$@" >"$TMP/args"\nexit 12\n' >"$TMP/bin/rofi-real"
chmod +x "$TMP/bin/rofi-real"
printf '%s\n' '<b>Banco & Cía</b>  ana      Personal' '<b>Wifi <casa></b>                   ' '<b>GitHub</b>       ana-dev  Dev     ' |
  ROFI_REAL="$TMP/bin/rofi-real" "$ROOT/hypr/comun/rofi/filas/rofi" -dmenu -p x
rc=$?
printf '%s\0' $'<b>Banco &amp; Cía</b>\n<small>ana · Personal</small>' \
  $'<b>Wifi &lt;casa></b>\n<small></small>' $'<b>GitHub</b>\n<small>ana-dev · Dev</small>' >"$TMP/esperado"
cmp "$TMP/esperado" "$TMP/filas" && ok filas_dos_lineas || fail filas_dos_lineas
# el código de salida indica qué atajo se pulsó: no se puede perder
[ $rc = 12 ] && ok filas_conserva_codigo || fail "filas_conserva_codigo (rc=$rc)"

# sin -no-custom, buscar algo inexistente y dar Enter devuelve -1, que rofi-rbw
# toma como la última entrada: escribiría la contraseña de otra cuenta
grep -qxF -- -no-custom "$TMP/args" && ok sin_coincidencia_no_elige || fail sin_coincidencia_no_elige

# un esquema roto no deja Super+B muerto si ya hay colores
echo '{}' >"$TMP/home/.local/state/caelestia/scheme.json"
touch -d '+1 minute' "$TMP/home/.local/state/caelestia/scheme.json"
correr 0
[ -e "$TMP/rofi-rbw.log" ] && ok esquema_roto_abre_igual || fail esquema_roto_abre_igual

exit $fails
