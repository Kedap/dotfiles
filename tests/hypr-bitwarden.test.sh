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
printf '#!/bin/sh\nprintf "%%s\\n" "$@" >"$TMP/rofi-rbw.log"\nexit "${SELECTOR_RC:-0}"\n' >"$TMP/bin/rofi-rbw"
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

# GDM deja /usr/bin antes de ~/.local/bin. El cliente que usa rofi-rbw
# debe ser el mismo que desbloquea la bóveda y admitir list --raw.
mkdir -p "$TMP/home/.local/bin"
cp "$TMP/bin/rbw" "$TMP/home/.local/bin/rbw"
printf '#!/bin/sh\nexit 2\n' >"$TMP/bin/rbw"
cp "$TMP/bin/rofi-rbw" "$TMP/home/.local/bin/rofi-rbw"
printf '#!/bin/sh\nrbw list --raw && touch "$TMP/selector.log"\n' >"$TMP/home/.local/bin/rofi-rbw"
correr 0
[ -e "$TMP/selector.log" ] && ok rbw_local_con_gdm || fail rbw_local_con_gdm
rm "$TMP/home/.local/bin/rofi-rbw"
SELECTOR_RC=2 correr 0
grep -q 'rofi-rbw' "$TMP/notify.log" 2>/dev/null && ok error_selector_avisa || fail error_selector_avisa

# filas/rofi: escapa el markup y pasa cada entrada a dos líneas
printf '#!/bin/sh\ncat >"$TMP/filas"\nprintf "%%s\\n" "$@" >"$TMP/args"\nexit 12\n' >"$TMP/bin/rofi-real"
chmod +x "$TMP/bin/rofi-real"
printf '%s\n' '<b>Banco & Cía</b>  ana      Personal' '<b>Wifi <casa></b>                   ' '<b>GitHub</b>       ana-dev  Dev     ' |
  ROFI_REAL="$TMP/bin/rofi-real" "$ROOT/hypr/comun/rofi/filas/rofi" -dmenu -p x
rc=$?
printf '%s\0' $'<b>Banco &amp; Cía</b>\n<span size="small" alpha="70%">ana · Personal</span>' \
  $'<b>Wifi &lt;casa></b>' $'<b>GitHub</b>\n<span size="small" alpha="70%">ana-dev · Dev</span>' >"$TMP/esperado"
cmp "$TMP/esperado" "$TMP/filas" && ok filas_dos_lineas || fail filas_dos_lineas
# el código de salida indica qué atajo se pulsó: no se puede perder
[ $rc = 12 ] && ok filas_conserva_codigo || fail "filas_conserva_codigo (rc=$rc)"

# Sin resultados, rofi devuelve -1, que rofi-rbw toma como la última entrada:
# usaría la contraseña de otra cuenta. El riel (20-25) también debe cancelar.
filtro() { # código salida → "código [salida]" que ve rofi-rbw
  printf '#!/bin/sh\ncat >/dev/null\n[ -n "%s" ] && echo "%s"\nexit %s\n' "$2" "$2" "$1" >"$TMP/bin/rofi-real"
  local s; s=$(echo '<b>x</b>' | RIEL="$TMP/riel" ROFI_REAL="$TMP/bin/rofi-real" "$ROOT/hypr/comun/rofi/filas/rofi" -dmenu); echo "$? [$s]"
}
bien=1
for c in 0 10 11 12 13 14; do [ "$(filtro $c -1)" = "1 []" ] || { bien=0; echo "      código $c: $(filtro $c -1)"; }; done
[ $bien = 1 ] && ok sin_resultado_no_elige || fail sin_resultado_no_elige
[ "$(filtro 13 3) $(filtro 0 0)" = "13 [3] 0 [0]" ] && ok atajos_de_rbw_intactos || fail atajos_de_rbw_intactos
[ "$(filtro 24 3) $(cat "$TMP/riel" 2>/dev/null)" = "1 [] 24" ] && ok riel_cancela_rbw || fail riel_cancela_rbw

# un esquema roto no deja Super+B muerto si ya hay colores
echo '{}' >"$TMP/home/.local/state/caelestia/scheme.json"
touch -d '+1 minute' "$TMP/home/.local/state/caelestia/scheme.json"
correr 0
[ -e "$TMP/rofi-rbw.log" ] && ok esquema_roto_abre_igual || fail esquema_roto_abre_igual

exit $fails
