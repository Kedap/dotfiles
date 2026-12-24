#!/usr/bin/env bash
# Pruebas de hypr/comun/rofi/captura.sh (con grim, slurp, rofi y hyprctl simulados).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
CAP="$ROOT/hypr/comun/rofi/captura.sh"
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}

mkdir -p "$TMP/bin" "$TMP/home" "$TMP/run"
cat >"$TMP/bin/rofi" <<'F'
#!/bin/bash
n=$(($(cat "$TMP/n" 2>/dev/null || echo 0) + 1)); echo $n >"$TMP/n"; cat >"$TMP/filas.$n"
IFS=' ' read -r rc salida < <(sed -n "${n}p" "$TMP/guion")
[ -n "$salida" ] && echo "$salida"; date +%s%3N >"$TMP/cierre"; exit "${rc:-1}"
F
cat >"$TMP/bin/grim" <<'F'
#!/bin/bash
date +%s%3N >"$TMP/foto"; echo "grim ${*:1:$#-1}" >>"$TMP/log"; echo PNG >"${!#}"
F
cat >"$TMP/bin/slurp" <<'F'
#!/bin/bash
cat >"$TMP/cajas"; [ -n "$AREA" ] || exit 1; echo "$AREA"
F
# dos monitores; el workspace 1 y el 2 se ven, el 3 no
cat >"$TMP/bin/hyprctl" <<'F'
#!/bin/bash
case $1 in
  monitors) echo '[{"name":"A","focused":false,"activeWorkspace":{"id":1},"specialWorkspace":{"id":0}},{"name":"B","focused":true,"activeWorkspace":{"id":2},"specialWorkspace":{"id":0}}]' ;;
  clients) echo '[{"class":"kitty","title":"a & b","at":[10,20],"size":[300,200],"workspace":{"id":1},"focusHistoryID":1,"mapped":true,"hidden":false},{"class":"oculta","title":"x","at":[0,0],"size":[9,9],"workspace":{"id":3},"focusHistoryID":2,"mapped":true,"hidden":false},{"class":"librewolf","title":"activa","at":[1920,0],"size":[800,600],"workspace":{"id":2},"focusHistoryID":0,"mapped":true,"hidden":false}]' ;;
esac
F
printf '#!/bin/bash\necho "wl-copy $* $(cat)" >>"$TMP/log"\n' >"$TMP/bin/wl-copy"
printf '#!/bin/bash\necho aviso >>"$TMP/log"\n' >"$TMP/bin/notify-send"
printf '#!/bin/bash\necho $$ >"$TMP/congela"; date +%%s%%3N >"$TMP/foto"\nexec sleep 5\n' >"$TMP/bin/hyprpicker"
printf '#!/bin/bash\necho "$HOME/Imagenes"\n' >"$TMP/bin/xdg-user-dir"
chmod +x "$TMP/bin/"*
correr() { # "args" [respuestas de rofi...]
  local a=$1; shift; rm -rf "$TMP"/{n,log,cajas,filas.*,home/Imagenes}; : >"$TMP/log"; printf '%s\n' "$@" >"$TMP/guion"
  HOME="$TMP/home" XDG_RUNTIME_DIR="$TMP/run" PATH="$TMP/bin:$PATH" timeout 10 "$CAP" $a >/dev/null 2>"$TMP/err"; rc=$?
}
log() { tr '\n' '|' <"$TMP/log"; }
fotos() { find "$TMP/home/Imagenes" -name '*.png' 2>/dev/null | wc -l; }
FIN='wl-copy --type image/png PNG|aviso|'
export AREA=""

correr repetir
es repetir_sin_area_pide_una "si 0" "$([ -e "$TMP/cajas" ] && echo si) $(fotos)"
AREA='5,6 70x80' correr area
es area "grim -g 5,6 70x80|$FIN 1" "$(log) $(fotos)"
es area_ofrece_ventanas '1920,0 800x600|10,20 300x200|' "$(tr '\n' '|' <"$TMP/cajas")"
correr repetir
es repetir "grim -g 5,6 70x80|$FIN" "$(log)"
correr area
es cancelar_no_deja_nada "0 " "$(fotos) $(log)"
correr pantalla
es pantalla "grim -o B|$FIN" "$(log)"
correr escritorio
es escritorio "grim |$FIN" "$(log)"

# si algo falla, la pantalla no se queda congelada
congelada() { kill -0 "$(cat "$TMP/congela")" 2>/dev/null && echo si || echo no; }
cp -r "$TMP/bin" "$TMP/bien"
printf '#!/bin/bash\nexit 1\n' >"$TMP/bin/grim"; AREA='5,6 70x80' correr area
es sin_espacio_no_congela "1 no" "$rc $(congelada)"
cp "$TMP/bien/grim" "$TMP/bin/"; printf '#!/bin/bash\nexit 1\n' >"$TMP/bin/notify-send"; AREA='5,6 70x80' correr area
es sin_avisos_captura_igual "0 no 1" "$rc $(congelada) $(fotos)"
cp "$TMP/bien/notify-send" "$TMP/bin/"

# menú: una tecla por opción (a v p e r = códigos 10-14) o Enter sobre la fila
AREA='1,1 2x2' correr "" "10 0"; es tecla_a 'grim -g 1,1 2x2' "$(head -1 "$TMP/log")"
correr "" "12 0"; es tecla_p 'grim -o B' "$(head -1 "$TMP/log")"
correr "" "13 0"; es tecla_e 'grim ' "$(head -1 "$TMP/log")"
correr "" "14 0"; es tecla_r 'grim -g 1,1 2x2' "$(head -1 "$TMP/log")"
correr "" "0 3"; es enter_en_fila 'grim ' "$(head -1 "$TMP/log")"
correr "" "11 0" "0 0"; es ventana_activa_primero 'grim -g 1920,0 800x600' "$(head -1 "$TMP/log")"
es ventana_filas '<b>activa</b>&#10;<span size="small" alpha="70%">librewolf</span>|<b>a &amp; b</b>&#10;<span size="small" alpha="70%">kitty</span>|' "$(tr '\n' '|' <"$TMP/filas.2")"
correr "" "11 0" "0 1"; es ventana_elegida 'grim -g 10,20 300x200' "$(head -1 "$TMP/log")"
correr "" "11 0" "1"; es ventana_cancelada "0 " "$(fotos) $(log)"
correr "" "24 0"; es riel 24 $rc

# rofi tarda 0.4 s en desvanecerse: antes de eso saldría en la foto (o en la pantalla congelada)
espera() { [ $(($(cat "$TMP/foto") - $(cat "$TMP/cierre"))) -ge 500 ] && echo si || echo "$(($(cat "$TMP/foto") - $(cat "$TMP/cierre"))) ms"; }
correr "" "12 0"; es sin_menu_en_pantalla si "$(espera)"
correr "" "11 0" "0 0"; es sin_menu_en_ventana si "$(espera)"
correr "" "10 0"; es sin_menu_en_area si "$(espera)"

# --- grabación --- (g t s = códigos 15-17)
cat >"$TMP/bin/gpu-screen-recorder" <<'F'
#!/bin/bash
echo "gsr $*" >>"$TMP/log"; [ -z "$ROTO" ] || { echo "sin codificador" >&2; exit 1; }
trap 'echo VIDEO >"${!#}"; exit 0' INT
while :; do sleep .1; done
F
printf '#!/bin/bash\necho "pkill $*" >>"$TMP/log"\n' >"$TMP/bin/pkill"
printf '#!/bin/bash\necho "aviso $*" >>"$TMP/log"\n' >"$TMP/bin/notify-send"
chmod +x "$TMP/bin/"*
videos() { find "$TMP/home/Imagenes/Grabaciones" -name '*.mp4' 2>/dev/null | wc -l; }
grabando() { HOME="$TMP/home" XDG_RUNTIME_DIR="$TMP/run" PATH="$TMP/bin:$PATH" "$CAP" estado | jq -r '.class // "-"'; }
sin_borrar() { : >"$TMP/log"; HOME="$TMP/home" XDG_RUNTIME_DIR="$TMP/run" PATH="$TMP/bin:$PATH" timeout 15 "$CAP" $1 >/dev/null 2>"$TMP/err"; rc=$?; sleep .2; }

es sin_grabar - "$(grabando)"
sin_borrar detener; es detener_sin_grabar "0 0" "$rc $(grep -c aviso "$TMP/log")"
AREA='5,-6 70x80' correr grabar-area
es graba_area "1 grabando" "$(grep -c -- '^gsr -w region -region 70x80+5+-6 ' "$TMP/log") $(grabando)"
es sin_sonido_salvo_que_lo_pidas 0 "$(grep -c '^gsr .* -a ' "$TMP/log")"
es avisa_a_la_barra 1 "$(grep -c 'pkill -RTMIN+10 -x waybar' "$TMP/log")"
sin_borrar grabar; es no_graba_dos_a_la_vez "0 0 grabando" "$rc $(grep -c ^gsr "$TMP/log") $(grabando)"
sin_borrar detener
es detener_guarda "0 1 - VIDEO" "$rc $(videos) $(grabando) $(cat "$TMP/home/Imagenes/Grabaciones/"*.mp4)"
es detener_copia_y_avisa "1 1" "$(grep -c 'wl-copy --type text/uri-list file:///.*mp4' "$TMP/log") $(grep -c '^aviso .*Grabación' "$TMP/log")"
correr "" "17 0"; es graba_pantalla_con_sonido 1 "$(grep -c -- '^gsr -w B .*-a default_output' "$TMP/log")"
sin_borrar ""; es menu_ofrece_detener 1 "$(printf '15 0\n' >"$TMP/guion"; rm -f "$TMP/n"; sin_borrar ""; grep -c 'Detener' "$TMP/filas.1")"
es menu_g_detiene - "$(grabando)"
ROTO=1 correr grabar; es grabacion_fallida "1 - 1" "$rc $(grabando) $(grep -c '^aviso .*sin codificador' "$TMP/log")"
correr grabar-area; es area_cancelada_no_graba "0 -" "$(grep -c ^gsr "$TMP/log") $(grabando)"
echo "$$ x" >"$TMP/run/hypr-grabacion"; sin_borrar detener; es pid_ajeno - "$(grabando)"

exit $fails
