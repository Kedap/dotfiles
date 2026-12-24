#!/usr/bin/env bash
# Pruebas de los modos de rofi (con rofi y los programas de escritorio simulados).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
M="$ROOT/hypr/comun/rofi"
unset HYPR_PERFIL # la sesión del lab lo define
export QUICKSHELL=no-existe # nunca el bloqueo real en la pantalla de quien prueba
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}

mkdir -p "$TMP/bin" "$TMP/home" "$TMP/datos/applications"
# rofi falso: guarda las filas de la apertura N en filas.N y responde con la línea N de guion
cat >"$TMP/bin/rofi" <<'F'
#!/bin/bash
n=$(($(cat "$TMP/n" 2>/dev/null || echo 0) + 1)); echo $n >"$TMP/n"
cat >"$TMP/filas.$n"
printf '%s\n' "$@" >"$TMP/args.$n"
IFS=' ' read -r rc salida < <(sed -n "${n}p" "$TMP/guion")
[ -n "$salida" ] && echo "$salida"
exit "${rc:-1}"
F
# cada programa simulado anota sus argumentos y lo que recibe por stdin
for p in wl-copy wtype kitty notify-send; do
  printf '#!/bin/bash\n[ -p /dev/stdin ] || [ -f /dev/stdin ] && e=$(cat)\necho "%s $*|$e" >>"$TMP/log"\n' $p >"$TMP/bin/$p"
done
chmod +x "$TMP/bin/"*
correr() { # script, luego un "código salida" por apertura
  local s=$1; shift; rm -f "$TMP"/{n,log,filas.*,args.*}; : >"$TMP/log"; printf '%s\n' "$@" >"$TMP/guion"
  HOME="$TMP/home" XDG_DATA_HOME="$TMP/datos" XDG_DATA_DIRS="$TMP/nada" XDG_CURRENT_DESKTOP=Hyprland \
    PATH="$TMP/bin:$PATH" timeout 10 "$M/$s" </dev/null 2>"$TMP/err"
  rc=$?; sleep .2
}

# --- apps ---
app() { printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s\n%s\n' "$2" "$3" "$4" >"$TMP/datos/applications/$1.desktop"; }
app z 'Tom & <Jerry>' "sh -c 'echo tom >\$TMP/log'" 'Comment=Gato y ratón'
app a 'Abeja' "sh -c 'echo abeja >\$TMP/log'" 'Icon=abeja'
app o 'Oculta' true 'NoDisplay=true'
app t 'Monitor' 'btop --x %U' 'Terminal=true'
correr apps.sh "1"
es apps_filas 3 "$(wc -l <"$TMP/filas.1")"
es apps_escapa 1 "$(grep -acF '<b>Tom &amp; &lt;Jerry&gt;</b>&#10;<span size="small" alpha="70%">Gato y ratón</span>' "$TMP/filas.1")"
es apps_sin_detalle_una_linea 1 "$(tr '\0' '\n' <"$TMP/filas.1" | grep -cxF '<b>Abeja</b>')"
es apps_icono 1 "$(tr '\0\037' '|=' <"$TMP/filas.1" | grep -cF '|icon=abeja')"
correr apps.sh "0 2"
es apps_abre_la_elegida tom "$(cat "$TMP/log")"
correr apps.sh "0 2"
es apps_de_terminal 'kitty -e btop --x|' "$(cat "$TMP/log")"
# las que más abres, primero; Tom y Monitor llevan una vez cada una
correr apps.sh "0 0" # empatadas: Monitor, Tom, Abeja
correr apps.sh "1"
es apps_por_uso "Monitor Tom Abeja" "$(tr '\0' '\n' <"$TMP/filas.1" | sed -n 's/^<b>\(\w*\).*/\1/p' | xargs)"
correr apps.sh "24"
es apps_riel 24 $rc

# --- calculadora ---
correr calc.sh "0 -1 2^10/4" "0 0 "
es calc_evalua 1 "$(grep -c '<b>256</b>' "$TMP/filas.2")"
es calc_copia 'wl-copy |256' "$(cat "$TMP/log")"
# con un resultado en pantalla, escribir otra cuenta la calcula aunque coincida con la fila
correr calc.sh "0 -1 2^10/4" "0 0 2+3" "1"
es calc_encadena '1 ' "$(grep -c '<b>5</b>' "$TMP/filas.3") $(cat "$TMP/log")"
correr calc.sh "0 -1 \$(touch $TMP/mal)" "1"
es calc_no_ejecuta no "$([ -e "$TMP/mal" ] && echo si || echo no)"
correr calc.sh "21 -1 2+2"
es calc_riel 21 $rc

# --- agenda ---
printf '#!/bin/sh\nprintf %%s "$COPIADO"\n' >"$TMP/bin/wl-paste"
printf '#!/bin/sh\necho "thunderbird $*" >>"$TMP/log"\n' >"$TMP/bin/thunderbird"
printf '#!/bin/sh\n[ "$1" = clients ] && echo "[{\\"class\\":\\"net.thunderbird.Thunderbird\\"}]" || echo "hyprctl $*" >>"$TMP/log"\n' >"$TMP/bin/hyprctl"
chmod +x "$TMP/bin/"{wl-paste,thunderbird,hyprctl}
export XDG_RUNTIME_DIR="$TMP" COPIADO='Liga: https://meet.google.com/abc-defg-hij'
frase() { # apertura: la frase, con el hueco activo entre corchetes
  python3 - "$TMP/args.$1" <<'P'
import re, sys
t = open(sys.argv[1]).read()
v = dict(re.findall(r'(textbox-\w+|entry) \{ (?:content|placeholder): "(.*)"\n;', t))
hijos = re.search(r"children: \[ textbox-pacman, (.*), relleno", t)[1].split(", ")
print(" ".join(f"[{v[h]}]" if h == "entry" else v[h] for h in hijos))
P
}
uso="$TMP/home/.local/state/hypr-rofi/agenda"
correr agenda.sh "0 -1 " "11 -1 <Ana>" "11 1 mañ" "0 -1 16:30" "0 0 "
es agenda_frase "Junta con [Ana] hoy a las 12pm por 1 hora" "$(frase 1)"
es agenda_pide_nombre 1 "$(grep -c 'Escribe con quién' "$TMP/args.2")"
es agenda_avanza "Junta con <Ana> [hoy] a las 12pm por 1 hora|Junta con <Ana> mañana a las [12pm] por 1 hora" "$(frase 3)|$(frase 4)"
es agenda_revisa 1 "$(grep -c '<b>Junta con &lt;Ana&gt;</b>.*16:30–17:30.*meet.google.com/abc-defg-hij' "$TMP/filas.5")"
es agenda_abre 1 "$(grep -c "^thunderbird $TMP/agenda.ics" "$TMP/log")"
es agenda_se_enfoca 1 "$(grep -c 'hyprctl dispatch .*thunderbird' "$TMP/log")"
es agenda_privada "600 600" "$(stat -c %a "$TMP/agenda.ics" "$uso" | xargs)"
# lo usado se propone, y basta aceptar cada hueco
correr agenda.sh "0 0 " "0 0 " "0 0 " "0 0 "
es agenda_recuerda "Junta con [<Ana>] mañana a las 16:30 por 1 hora" "$(frase 1)"
es agenda_solo_enter 1 "$(grep -c '<b>Junta con &lt;Ana&gt;</b>.*16:30–17:30' "$TMP/filas.4")"
correr agenda.sh "0 -1 conmigo" "0 -1 28/12" "11 -1 11pm" "11 -1 30" "0 0 "
es agenda_conmigo_y_duracion 1 "$(grep -c '<b>Junta conmigo</b>.*28 de diciembre · 23:00–23:30' "$TMP/filas.5")"
es agenda_no_recuerda_fechas 0 "$(grep -c '28/12' "$uso")"
correr agenda.sh "12 -1 " "0 2 " "10 -1 Eva" "0 0 Eva" "0 -1 nunca" "1"
es agenda_cambia_tipo "Demo con Eva" "$(frase 5 | cut -c1-12)"
es agenda_sin_enlace 1 "$(grep -c 'Sin enlace' "$TMP/args.4")"
es agenda_dia_raro 1 "$(grep -c 'No entiendo el día' "$TMP/args.6")"
correr agenda.sh "0 -1 Demo Ana mañana 16:30" "1"
es agenda_de_corrido 1 "$(grep -c '<b>Demo Ana</b>.*16:30–17:30' "$TMP/filas.2")"
rm "$uso"
correr agenda.sh "21 -1 x"
es agenda_riel 21 $rc

# --- emoji ---
es emoji_tabla "si 0" "$([ "$(wc -l <"$M/emoji.tsv")" -gt 1000 ] && echo si) $(awk -F'\t' 'NF!=3||$1==""||$2==""' "$M/emoji.tsv" | wc -l)"
es emoji_en_espanol 1 "$(grep -P '^😂\t' "$M/emoji.tsv" | grep -c risa)"
n=$(grep -nP '^😂\t' "$M/emoji.tsv" | cut -d: -f1)
correr emoji.sh "0 $((n - 1))"
es emoji_se_busca_por_termino 1 "$(sed -n "${n}p" "$TMP/filas.1" | tr '\0\037' '\n\n' | grep -A1 -x meta | grep -c risa)"
es emoji_copia_y_escribe $'wl-copy |😂\nwtype 😂|' "$(cat "$TMP/log")"
correr emoji.sh "22 5"
es emoji_riel "22 " "$rc $(cat "$TMP/log")"

# --- portapapeles ---
cat >"$TMP/bin/cliphist" <<'F'
#!/bin/bash
[ "$1" != -preview-width ] || shift 2
case $1 in
  list) printf '9\tuno\n8\tTom & <b>"Jerry"</b>\n7\ttres\n' ;;
  decode) echo "decode $(cat)" >>"$TMP/log"; printf 'CONTENIDO' ;;
  delete) echo "delete $(cat)" >>"$TMP/log" ;;
esac
F
printf '#!/bin/bash\n[ "$1" = activewindow ] && echo "{\\"class\\":\\"$CLASE\\"}" || echo "hyprctl $*" >>"$TMP/log"\n' >"$TMP/bin/hyprctl"
for p in systemctl loginctl; do printf '#!/bin/bash\necho "%s $*" >>"$TMP/log"\n' $p >"$TMP/bin/$p"; done
chmod +x "$TMP/bin/"*
export CLASE=librewolf
correr portapapeles.sh "0 1"
es pega_en_app $'decode 8\tTom & <b>"Jerry"</b>\nwl-copy |CONTENIDO\nwtype -M ctrl v|' "$(cat "$TMP/log")"
CLASE=kitty correr portapapeles.sh "0 0"
es pega_en_terminal 'wtype -M ctrl -M shift v|' "$(tail -1 "$TMP/log")"
correr portapapeles.sh "10 2" "1"
es borra_y_sigue "delete 7	tres 2" "$(cat "$TMP/log") $(cat "$TMP/n")"
correr portapapeles.sh "10 -1" "1"
es borrar_sin_resultados_no_borra "" "$(cat "$TMP/log")"
correr portapapeles.sh "20 0"
es portapapeles_riel "20 " "$rc $(cat "$TMP/log")"

# imágenes: miniatura en la fila, caché que se limpia y Ctrl+V también en terminales
cat >"$TMP/bin/cliphist" <<'F'
#!/bin/bash
[ "$1" != -preview-width ] || shift 2
case $1 in
  list) printf '9\t[[ binary data 212 KiB png 1920x1080 ]]\n8\ta <b> uno dos tres cuatro cinco seis siete ocho nueve diez\n' ;;
  decode) l=$(cat); echo "decode ${l%%$'\t'*}" >>"$TMP/log"; printf 'PNG' ;;
esac
F
mini="$TMP/run/hypr-portapapeles"; export XDG_RUNTIME_DIR="$TMP/run"; chmod 700 "$TMP/run" 2>/dev/null
mkdir -p "$mini"; echo vieja >"$mini/3-vieja"
CLASE=kitty correr portapapeles.sh "0 0"
tr '\n\036' '\v\n' <"$TMP/filas.1" >"$TMP/f"; mv "$TMP/f" "$TMP/filas.1" # una entrada por línea; \v donde se parte
es imagen_se_pega_con_ctrl_v 'wtype -M ctrl v|' "$(tail -1 "$TMP/log")"
es imagen_fila "Imagen · 1920x1080 · 212 KiB · png" "$(head -1 "$TMP/filas.1" | tr '\0' '\n' | head -1)"
icono=$(head -1 "$TMP/filas.1" | tr '\0\037' '\n\n' | tail -1)
es imagen_miniatura "PNG 700" "$(cat "$icono" 2>/dev/null) $(stat -c %a "$mini")"
es texto_se_busca_entero 1 "$(sed -n 2p "$TMP/filas.1" | tr '\0\037' '\n\n' | grep -A1 -x meta | grep -c 'seis siete ocho nueve diez')"
es texto_sin_escapar_de_mas $'a <b> uno dos tres cuatro cinco\vseis siete ocho nueve diez' "$(sed -n 2p "$TMP/filas.1" | tr '\0' '\n' | head -1)"
es cache_limpia 1 "$(ls "$mini" | wc -l)"
es miniaturas_fuera_del_disco no "$([ -e "$TMP/home/.cache/hypr-rofi/portapapeles" ] && echo si || echo no)"
es texto_sin_icono 0 "$(sed -n 2p "$TMP/filas.1" | tr '\0' '\n' | grep -c '^icon')"
correr portapapeles.sh "1"
es miniatura_en_cache "" "$(cat "$TMP/log")"

# --- sesión --- (orden: Bloquear, Suspender, Salir, Reiniciar, Apagar; confirmar: Cancelar, acción)
correr sesion.sh "0 0"; es sesion_bloquear 'loginctl lock-session' "$(cat "$TMP/log")"
printf '#!/bin/bash\necho "hyprlock" >>"$TMP/log"\n' >"$TMP/bin/hyprlock"; printf '#!/bin/bash\nexit 1\n' >"$TMP/bin/pidof"; chmod +x "$TMP/bin/"{hyprlock,pidof}
HYPR_PERFIL=lab correr sesion.sh "0 0"; es sesion_bloquear_lab 'hyprlock' "$(cat "$TMP/log")"
mkdir -p "$TMP/run/hypr/s"; sleep 60 & echo $! >"$TMP/run/hypr/s/hyprland.lock"
printf '#!/bin/bash\necho "inhibe $1" >>"$TMP/log"; sleep 60\n' >"$TMP/bin/systemd-inhibit"; printf '#!/bin/sh\n:\n' >"$TMP/bin/pkill"; chmod +x "$TMP/bin/"*
en_lab() { XDG_RUNTIME_DIR="$TMP/run" HYPRLAND_INSTANCE_SIGNATURE=s HYPR_PERFIL=lab correr sesion.sh "$@"; }
en_lab "0 2"; es sesion_despierto 'inhibe --what=idle:sleep' "$(cat "$TMP/log")"
es sesion_despierto_se_puede_apagar 1 "$(en_lab 1; grep -c 'Dejar dormir' "$TMP/filas.1")"
en_lab "0 1"; es sesion_suspender_apaga_el_modo "systemctl suspend no" "$(cat "$TMP/log") $([ -e "$TMP/run/hypr-modo-s" ] && echo si || echo no)"
en_lab "0 6" "0 1"; es lab_apagar 'systemctl poweroff' "$(cat "$TMP/log")"
kill %% 2>/dev/null
correr sesion.sh "1"; es caelestia_sin_despierto 5 "$(wc -l <"$TMP/filas.1")"
correr sesion.sh "0 1"; es sesion_suspender 'systemctl suspend' "$(cat "$TMP/log")"
correr sesion.sh "0 4" "0 0"; es apagar_cancelado "" "$(cat "$TMP/log")"
correr sesion.sh "0 4" "1"; es apagar_escape "" "$(cat "$TMP/log")"
correr sesion.sh "0 4" "0 1"; es apagar_confirmado 'systemctl poweroff' "$(cat "$TMP/log")"
correr sesion.sh "0 3" "0 1"; es reiniciar_confirmado 'systemctl reboot' "$(cat "$TMP/log")"
correr sesion.sh "0 2" "0 1"; es salir_confirmado 'hyprctl dispatch hl.dsp.exit()' "$(cat "$TMP/log")"

# --- notificaciones ---
printf '#!/bin/bash\necho '"'"'[{"id":2,"app_name":"Claude","summary":"A & B","body":"<i>dos\\nlíneas"},{"id":1,"app_name":"x","summary":"Uno","body":""}]'"'"'\n' >"$TMP/bin/makoctl"
chmod +x "$TMP/bin/makoctl"
correr notificaciones.sh "1"
es notificaciones_filas '<b>A &amp; B</b>&#10;<span size="small" alpha="70%">Claude · &lt;i&gt;dos líneas</span>|<b>Uno</b>&#10;<span size="small" alpha="70%">x</span>|' "$(tr '\n' '|' <"$TMP/filas.1")"
printf '#!/bin/bash\nexit 1\n' >"$TMP/bin/makoctl"
correr notificaciones.sh "1"
es sin_mako_avisa "0 1" "$(ls "$TMP"/filas.* 2>/dev/null | wc -l) $(grep -c '^notify-send' "$TMP/log")"

# --- multimedia ---
magick -size 60x20 xc:red "$TMP/portada.png"
cat >"$TMP/bin/playerctl" <<'F'
#!/bin/bash
case $1 in
  status) [ -n "$SIN_MUSICA" ] && exit 1; echo Playing ;;
  metadata) case $3 in *title*) echo 'Tú & <yo>' ;; *artist*) echo 'Café' ;; *artUrl*) echo "file://$TMP/portada.png" ;; esac ;;
  *) echo "playerctl $*" >>"$TMP/log" ;;
esac
F
chmod +x "$TMP/bin/playerctl"
correr media.sh "0 2" "0 1" "1"
es media_controles $'playerctl next\nplayerctl play-pause' "$(cat "$TMP/log")"
es media_sigue_abierto_en_su_boton "1 2 1" "$(for i in 1 2 3; do grep -x -A1 -e -selected-row "$TMP/args.$i" | tail -1; done | xargs)"
es media_escapa 1 "$(grep -c '<b>Tú &amp; &lt;yo&gt;</b>' "$TMP/args.1")"
es media_portada 1 "$(grep -c "url(\"$TMP/home/.cache/hypr-rofi/portada/" "$TMP/args.1")"
es media_portada_cuadrada 1 "$(magick identify -format '%[fx:w==h]' "$TMP"/home/.cache/hypr-rofi/portada/*)"
SIN_MUSICA=1 correr media.sh "1"
es media_sin_reproductor "0 1" "$(ls "$TMP"/filas.* 2>/dev/null | wc -l) $(grep -c '^notify-send' "$TMP/log")"

exit $fails
