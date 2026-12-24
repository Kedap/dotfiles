#!/usr/bin/env bash
# Pruebas de hypr/shell/bin/brillo.sh (con brightnessctl, ddcutil y hyprctl simulados).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
mkdir -p "$TMP/bin" "$TMP/run"
cat >"$TMP/bin/hyprctl" <<'F'
#!/bin/bash
echo '[{"name":"eDP-1","focused":'$([ "$FOCO" = eDP-1 ] && echo true || echo false)'},{"name":"HDMI-A-1","focused":'$([ "$FOCO" = HDMI-A-1 ] && echo true || echo false)'},{"name":"DP-1","focused":'$([ "$FOCO" = DP-1 ] && echo true || echo false)'}]'
F
# $TMP/laptop guarda el valor crudo; el máximo es $MAX
cat >"$TMP/bin/brightnessctl" <<'F'
#!/bin/bash
[ -s "$TMP/laptop" ] || exit 1
case "$*" in
  "-m "*) echo "intel_backlight,backlight,$(<"$TMP/laptop"),1%,${MAX:-10000}" ;;
  *) echo "${!#}" >"$TMP/laptop" ;;
esac
F
# HDMI-A-1 está en el bus 4 y va de 0 a 200; DP-1 no admite DDC/CI
cat >"$TMP/bin/ddcutil" <<'F'
#!/bin/bash
echo "$*" >>"$TMP/ddc"
case "$*" in
  *detect*) printf 'Invalid display\n   I2C bus:          /dev/i2c-7\n   DRM connector:    card1-DP-1\n\nDisplay 1\n   I2C bus:          /dev/i2c-%s\n   DRM connector:    card1-HDMI-A-1\n' "$(<"$TMP/bus")" ;;
  *"--bus $(<"$TMP/bus")"*getvcp*) echo "VCP 10 C $(<"$TMP/externa") 200" ;;
  *"--bus $(<"$TMP/bus")"*setvcp*) echo "${!#}" >"$TMP/externa" ;;
  *) exit 1 ;;
esac
F
printf '#!/bin/bash\necho "$*" >>"$TMP/avisos"; echo 7\n' >"$TMP/bin/notify-send"
printf '#!/bin/bash\n[ -n "$ISLA" ] || exit 1\necho "${*:3}" >>"$TMP/isla"\n' >"$TMP/bin/quickshell"
chmod +x "$TMP/bin/"*
brillo() { rm -f "$TMP"/{avisos,ddc,isla}; touch "$TMP"/{avisos,ddc,isla}; XDG_RUNTIME_DIR="$TMP/run" PATH="$TMP/bin:$PATH" timeout 10 "$ROOT/hypr/shell/bin/brillo.sh" "$@" 2>/dev/null; rc=$?; }
crudo() { cat "$TMP/laptop"; }
echo 4 >"$TMP/bus"; echo 100 >"$TMP/externa"; echo 5000 >"$TMP/laptop"
export FOCO=eDP-1 ISLA= MAX=10000

# El ojo nota más los cambios con poca luz: 0 % es 1 % de luz, 50 % es 26 % y 100 % es todo
brillo poner eDP-1 0; a=$(crudo); brillo poner eDP-1 50; b=$(crudo); brillo poner eDP-1 100
es curva "100 2575 10000" "$a $b $(crudo)"
brillo poner eDP-1 37; es listar "eDP-1 37|HDMI-A-1 50" "$(brillo listar | paste -sd'|')"
brillo sube; a=$(brillo listar | head -1); brillo sube; b=$(brillo listar | head -1); brillo baja
es de_5_en_5 "eDP-1 40 eDP-1 45 eDP-1 40" "$a $b $(brillo listar | head -1)"
brillo poner eDP-1 0; brillo baja; a=$(crudo); brillo poner eDP-1 100; brillo sube
es topes "100 10000" "$a $(crudo)"
brillo poner eDP-1 900; a=$(crudo); brillo poner eDP-1 x; es valores_raros "10000 2 10000" "$a $rc $(crudo)"
# Con pocos niveles (MAX=15), cada toque mueve al menos uno
MAX=15; echo 1 >"$TMP/laptop"; brillo sube; a=$(crudo); brillo sube
es pocos_niveles "2 3" "$a $(crudo)"; MAX=10000

brillo poner eDP-1 55; brillo sube
es sin_isla_avisa 1 "$(grep -c 'int:value:60 .*Brillo de la laptop 60 %' "$TMP/avisos")"
brillo sube; es reemplaza_el_aviso 1 "$(grep -c -- '-r 7 ' "$TMP/avisos")"
ISLA=1 brillo baja; es con_isla_no_avisa "ipc call isla brillo eDP-1 60 0" "$(cat "$TMP/isla") $(grep -c . "$TMP/avisos")"
ISLA=1 brillo poner eDP-1 10; es poner_no_dice_nada "0 0" "$(grep -c . "$TMP/isla") $(grep -c . "$TMP/avisos")"

FOCO=HDMI-A-1; brillo sube
es externa "110 1" "$(cat "$TMP/externa") $(grep -c 'Brillo de HDMI-A-1 55 %' "$TMP/avisos")"
rm -f "$TMP/run/hypr-brillo/HDMI-A-1"; brillo baja; brillo poner HDMI-A-1 30
es externa_recuerda_el_bus "60 0" "$(cat "$TMP/externa") $(grep -c detect "$TMP/ddc")"
echo 9 >"$TMP/bus"; brillo sube
es externa_cambia_de_bus 70 "$(cat "$TMP/externa")"
FOCO=DP-1; brillo poner eDP-1 50; brillo sube
es sin_ddc_ajusta_la_laptop "eDP-1 55 70 1" "$(brillo listar | head -1) $(cat "$TMP/externa") $(brillo sube; grep -c 'DP-1 no deja' "$TMP/avisos")"
: >"$TMP/laptop"; brillo sube
es sin_nada_avisa "1 1" "$rc $(grep -c 'DP-1 no deja' "$TMP/avisos")"
# Con la tecla sostenida, lo que llega mientras el monitor responde se descarta
echo 5000 >"$TMP/laptop"; exec 8>"$TMP/run/hypr-brillo/candado"; flock 8
FOCO=eDP-1 brillo sube; es no_se_acumulan "0 5000" "$rc $(crudo)"
flock -u 8
brillo; es sin_argumento 2 $rc

exit $fails
