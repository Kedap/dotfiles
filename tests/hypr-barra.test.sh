#!/usr/bin/env bash
# Pruebas de los módulos propios de la barra, con un tmux aislado y un rbw falso.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
export TMP REAL_TMUX
REAL_TMUX=$(command -v tmux)
SRV="hypr-barra-test-$$"
trap '"$REAL_TMUX" -L "$SRV" kill-server 2>/dev/null; rm -rf "$TMP"' EXIT
exec </dev/null

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
mkdir -p "$TMP/bin" "$TMP/sin"
printf '#!/bin/sh\n[ "$1" = unlocked ] && exit ${RBW:-0}\necho "rbw $*" >>"$TMP/log"\n' >"$TMP/bin/rbw"
printf '#!/bin/sh\necho "hyprctl $*" >>"$TMP/log"\n' >"$TMP/bin/hyprctl"
printf '#!/bin/sh\necho "pkill $*" >>"$TMP/log"\n' >"$TMP/bin/pkill"
chmod +x "$TMP/bin/"*
PATH="$TMP/bin:$PATH"
BIN="$ROOT/hypr/shell/bin"
unset TMUX_PANE

# --- agentes ---
export TMUX="$TMP/no-hay-servidor,0,0"
es sin_tmux '0 ""' "$(o=$("$BIN/agentes.sh"); echo "$? $(jq -c .text <<<"$o")")"

env -u TMUX "$REAL_TMUX" -L "$SRV" -f /dev/null new-session -d -s t -x 200 -y 50 'sleep 600'
SOCKET=$(env -u TMUX "$REAL_TMUX" -L "$SRV" display -p '#{socket_path}')
export TMUX="$SOCKET,0,0"
for i in 2 3 4; do tmux new-window -d -t t: 'sleep 600'; done
mapfile -t P < <(tmux list-panes -a -F '#{pane_id}')
pon() { tmux set-option -p -t "$1" @agent_pane_state "$2"; tmux set-option -p -t "$1" @agent_name "$3"; }
texto() { "$BIN/agentes.sh" | jq -r .text; }

pon "${P[0]}" working Claude; pon "${P[1]}" done Codex
es nadie_espera "" "$(texto)"
pon "${P[2]}" blocked Claude
es espera_uno "Claude espera" "$(texto)"
pon "${P[3]}" blocked 'pi "<b>&'
es espera_dos "2 esperan" "$(texto)"
pon "${P[2]}" working Claude
es nombre_raro 'pi &quot;&lt;b&gt;&amp; espera' "$(texto)"
: >"$TMP/log"; XDG_CACHE_HOME="$TMP" "$BIN/agentes.sh" ir
es ir_salta_al_que_espera "${P[3]}" "$(tmux display -p -t t '#{pane_id}')"
es ir_enfoca_la_terminal 1 "$(grep -c 'hyprctl dispatch.*kitty' "$TMP/log")"

# --- bóveda ---
es boveda_abierta abierta "$(RBW=0 "$BIN/boveda.sh" | jq -r .class)"
es boveda_cerrada cerrada "$(RBW=1 "$BIN/boveda.sh" | jq -r .class)"
: >"$TMP/log"; "$BIN/boveda.sh" bloquear
es boveda_bloquear "rbw lock|pkill -RTMIN+8 -x waybar" "$(paste -sd'|' "$TMP/log")"
for p in bash env jq; do ln -s "$(command -v $p)" "$TMP/sin/$p"; done
es boveda_sin_rbw '""' "$(PATH="$TMP/sin" "$BIN/boveda.sh" | jq -c .text)"

# --- configuración ---
es config_valida ok "$(ROOT=$ROOT python3 - 2>&1 <<'PY'
import json, os, re
raiz = os.environ["ROOT"]
texto = open(raiz + "/hypr/shell/waybar/config.jsonc").read()
c = json.loads(re.sub(r"(?m)^\s*//.*$", "", texto))
ordenes = 0
for lado in ("left", "center", "right"):
    assert c["modules-" + lado], lado
    for m in c["modules-" + lado]:
        assert m in c, f"{m} sin configurar"
for m, v in c.items():
    if not isinstance(v, dict): continue
    for k, orden in v.items():
        if not (k.startswith("on-") or k == "exec"): continue
        for ruta in re.findall(r"\$DOTFILES(/\S+)", orden):
            assert os.access(raiz + ruta, os.X_OK), f"{m}.{k}: {ruta} no se puede ejecutar"
            ordenes += 1
assert ordenes >= 5, ordenes
assert "notificaciones" in c["clock"]["on-click"]
especiales = re.findall(r"^    (\w+) = \{", open(raiz + "/hypr/shell/especiales.lua").read(), re.M)
assert len(especiales) == 5, especiales
css = open(raiz + "/hypr/shell/matugen/waybar.css").read()
# la isla (mako) solo puede tapar el reloj si el hueco lo deja Hyprland
assert c["exclusive"] is False and "{ top = 61," in open(raiz + "/hypr/shell/nucleo.lua").read()
simbolos = c["hyprland/workspaces"]["format-icons"]
for e in especiales: # "special" es también un estado de waybar: usa "default"
    assert simbolos.get(e if e != "special" else "default"), f"{e} no tiene icono"
for icono in re.findall(r'url\("(iconos/[^"]+)"\)', css):
    assert os.path.exists(f"{raiz}/hypr/shell/waybar/{icono}"), f"falta {icono}"
print("ok")
PY
)"
css=$(HOME="$TMP" matugen color hex '#7173ac' --config "$ROOT/hypr/shell/matugen/config.toml" --type scheme-tonal-spot --mode dark >/dev/null 2>&1; cat "$TMP/.cache/hypr-shell/waybar.css" 2>/dev/null)
es css_generado "1 0" "$(grep -c '@define-color primary #' <<<"$css") $(grep -c '{{' <<<"$css")"

es css_valido_para_gtk "" "$(ln -s "$ROOT/hypr/shell/waybar/iconos" "$TMP/.cache/hypr-shell/iconos"; NO_AT_BRIDGE=1 python3 - "$TMP/.cache/hypr-shell/waybar.css" 2>&1 <<'PY'
import sys, gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
Gtk.CssProvider().load_from_path(sys.argv[1])
PY
)"

# Si comparten capa, la que arranca después tapa a la otra: el reloj sale cortado y no recibe clics
es barra_debajo_de_la_isla '  "layer": "bottom",' "$(grep -oE '^  "layer": "[a-z]+",' "$ROOT/hypr/shell/waybar/config-isla.jsonc")"

exit $fails
