#!/usr/bin/env bash
# Pruebas de hypr/comun/rofi/proyectos.sh (con rofi, kitty y colores simulados).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PROYECTOS="$ROOT/hypr/comun/rofi/proyectos.sh"
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}

R="$TMP/home/Documentos/repos"
mkdir -p "$R/b.c/.git" "$R/a/.git" "$R/sin-git" "$R/con espacio/.git"

es listar $'a\nb.c\ncon espacio' "$("$PROYECTOS" --listar "$R")"
es sesion_punto b_c "$("$PROYECTOS" --nombre-sesion b.c)"
es sesion_dos_puntos x_y "$("$PROYECTOS" --nombre-sesion x:y)"

mkdir -p "$R/b_c/.git"; es sesion_sin_choques "b_c b_c_" "$(HOME="$TMP/home" "$PROYECTOS" --nombre-sesion b_c) $(HOME="$TMP/home" "$PROYECTOS" --nombre-sesion b.c)"; rmdir "$R/b_c/.git" "$R/b_c"

# Elegir una fila abre kitty en la sesión y la ruta de ESE repo.
mkdir -p "$TMP/bin"
printf '#!/bin/sh\ncat >/dev/null\n[ -n "$ELEGIR" ] || exit 1\necho "$ELEGIR"\n' >"$TMP/bin/rofi"
printf '#!/bin/sh\nprintf "%%s|" "$@" >"$TMP/kitty.log"\n' >"$TMP/bin/kitty"
printf '#!/bin/sh\n[ "$*" = "has-session -t =$SESION" ]\n' >"$TMP/bin/tmux"
chmod +x "$TMP/bin/"*
correr() { rm -f "$TMP/kitty.log"; HOME="$TMP/home" XDG_CACHE_HOME= XDG_STATE_HOME= PATH="$TMP/bin:$PATH" ELEGIR=$1 "$PROYECTOS"; }

correr 1
# Sesión nueva: grande a la izquierda (con el cursor), otro debajo y una columna a la derecha
nueva="-e|tmux|new-session|-A|-s|b_c|-c|$R/b.c|"
es abre_el_elegido_dividido "$nueva;|split-window|-h|-l|31%|-c|$R/b.c|;|split-window|-v|-l|28%|-t|{left}|-c|$R/b.c|;|select-pane|-t|{top-left}|" "$(cat "$TMP/kitty.log" 2>/dev/null)"
SESION=b_c correr 1
es retoma_sin_dividir "$nueva" "$(cat "$TMP/kitty.log" 2>/dev/null)"
correr ""
es cancelar_no_abre_nada "" "$(cat "$TMP/kitty.log" 2>/dev/null)"

# Prefijo + P: los mismos paneles desde el actual y en su carpeta, sin tocar los demás
S="paneles-$$"; t() { env -u TMUX -u TMUX_PANE tmux -L "$S" -f /dev/null "$@"; }
trap 'env -u TMUX -u TMUX_PANE tmux -L "$S" kill-server 2>/dev/null; rm -rf "$TMP"' EXIT
atajo() { eval "t $(sed -n 's/^bind P //p' "$ROOT/home/.tmux.conf")"; }
paneles() { t list-panes -F '#{pane_left},#{pane_top} #{pane_width}x#{pane_height} #{pane_active} #{b:pane_current_path}' | paste -sd'|'; }
t new-session -d -s x -x 210 -y 55 -c "$R/a" 'exec sleep 60'; t set -g default-command 'exec sleep 60'; sleep .3
atajo; sleep .3
es atajo_paneles "0,0 144x39 1 a|0,40 144x15 0 a|145,0 65x55 0 a" "$(paneles)"
t new-window -c "$R/a"; t split-window -h -c "$R/b.c"; sleep .3; atajo; sleep .3
es atajo_solo_divide_el_actual "4 a|b.c|b.c|b.c" "$(paneles | tr '|' '\n' | wc -l) $(paneles | tr '|' '\n' | awk '{print $NF}' | paste -sd'|')"
es tmux_conf_iguales "" "$(diff "$ROOT/.tmux.conf" "$ROOT/home/.tmux.conf")"

exit $fails
