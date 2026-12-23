#!/usr/bin/env bash
# Pruebas de los modos de rofi (con rofi y los programas de escritorio simulados).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
M="$ROOT/hypr/comun/rofi"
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
  local s=$1; shift; rm -f "$TMP"/{n,log,filas.*}; : >"$TMP/log"; printf '%s\n' "$@" >"$TMP/guion"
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
es apps_escapa 1 "$(grep -acF '<b>Tom &amp; &lt;Jerry&gt;</b>&#10;<small>Gato y ratón</small>' "$TMP/filas.1")"
es apps_icono 1 "$(tr '\0\037' '|=' <"$TMP/filas.1" | grep -cF '|icon=abeja')"
correr apps.sh "0 2"
es apps_abre_la_elegida tom "$(cat "$TMP/log")"
correr apps.sh "0 1"
es apps_de_terminal 'kitty -e btop --x|' "$(cat "$TMP/log")"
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

# --- emoji ---
es emoji_tabla "si 0" "$([ "$(wc -l <"$M/emoji.tsv")" -gt 1000 ] && echo si) $(awk -F'\t' 'NF!=3||$1==""||$2==""' "$M/emoji.tsv" | wc -l)"
es emoji_en_espanol 1 "$(grep -P '^😂\t' "$M/emoji.tsv" | grep -c risa)"
n=$(grep -nP '^😂\t' "$M/emoji.tsv" | cut -d: -f1)
correr emoji.sh "0 $((n - 1))"
es emoji_copia_y_escribe $'wl-copy |😂\nwtype 😂|' "$(cat "$TMP/log")"
correr emoji.sh "22 5"
es emoji_riel "22 " "$rc $(cat "$TMP/log")"

exit $fails
