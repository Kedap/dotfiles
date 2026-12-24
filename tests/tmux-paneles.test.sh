#!/usr/bin/env bash
# Pruebas del atajo de paneles (prefijo + P) de .tmux.conf.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}

R="$TMP/repos"; mkdir -p "$R/a" "$R/b.c"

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
