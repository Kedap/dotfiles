#!/usr/bin/env bash
# Pruebas de home/.local/bin/tmux-agent en un servidor tmux aislado.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
AGENT="$ROOT/home/.local/bin/tmux-agent"
TMP=$(mktemp -d)
# Los comandos de prueba necesitan que el shell de tmux ejecute directamente
# los procesos de muestra para que pane_current_command refleje sus nombres.
export TMP REAL_TMUX SHELL=/bin/bash
REAL_TMUX=$(command -v tmux)
SOCK_NAME="tmux-agent-test-$$"

cleanup() {
  "$REAL_TMUX" -L "$SOCK_NAME" kill-server 2>/dev/null
  rm -rf "$TMP"
}
trap cleanup EXIT

# --- stubs -------------------------------------------------------------------
mkdir -p "$TMP/bin" "$TMP/cache"
cat >"$TMP/bin/notify-send" <<'STUB'
#!/bin/sh
echo "$*" >>"$TMP/notify.log"
if [ -n "$AVISO" ]; then
  echo "$AVISO"
  for i in $(seq 1 70); do
    [ ! -f "$TMP/cerrado-$AVISO" ] || exit 0
    sleep .1
  done
  exit 0
fi
exec sleep "${NOTIFY_SLEEP:-0}"
STUB
cat >"$TMP/bin/busctl" <<'STUB'
#!/bin/bash
[[ $* == *" CloseNotification u "* ]] && touch "$TMP/cerrado-${!#}"
STUB
printf '#!/bin/sh\nexit 0\n' >"$TMP/bin/paplay"
cat >"$TMP/bin/tmux" <<'STUB'
#!/bin/sh
if [ "$1" = list-clients ]; then
  [ -n "$FAKE_FLAGS" ] && echo "$FAKE_FLAGS"
  exit 0
fi
exec "$REAL_TMUX" "$@"
STUB
chmod +x "$TMP/bin/"*

env -u TMUX -u TMUX_PANE "$REAL_TMUX" -L "$SOCK_NAME" -f /dev/null \
  new-session -d -s t -x 200 -y 50 'sleep 600'
SOCKET=$("$REAL_TMUX" -L "$SOCK_NAME" display -p '#{socket_path}')
export TMUX="$SOCKET,0,0"
export XDG_CACHE_HOME="$TMP/cache"
export PATH="$TMP/bin:$PATH"
export FAKE_FLAGS=""
export XDG_RUNTIME_DIR="$TMP/run" XDG_CONFIG_HOME="$TMP/config"; mkdir -p "$TMP/run"
PANE=$("$REAL_TMUX" display -p -t t '#{pane_id}')

# --- utilidades --------------------------------------------------------------
fails=0
check() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then
    echo "ok    $1"
  else
    echo "FALLA $1: esperado '$2', obtenido '$3'"
    fails=$((fails + 1))
  fi
}
t() { "$REAL_TMUX" "$@"; }
hook() { TMUX_PANE="$PANE" "$AGENT" "$@" </dev/null; }
state() { t display -p -t "$PANE" '#{@agent_pane_state}'; }
set_state() { t set-option -p -t "$PANE" @agent_pane_state "$1"; }
reset_notify() { sleep 0.5; : >"$TMP/notify.log"; }
notices() { sleep 0.5; wc -l <"$TMP/notify.log" | tr -d ' '; }

# --- Task 2: avisos ----------------------------------------------------------
set_state working; reset_notify
FAKE_FLAGS="attached,UTF-8" hook done Claude
check done_sin_foco_avisa:estado "done" "$(state)"
check done_sin_foco_avisa:avisos 1 "$(notices)"

set_state working; reset_notify
FAKE_FLAGS="attached,focused,UTF-8" hook done Claude
check done_con_foco_queda_idle:estado idle "$(state)"
check done_con_foco_queda_idle:avisos 0 "$(notices)"

# En la mochila la terminal conserva el foco aunque nadie la mire
echo "1 mochila" >"$TMP/run/hypr-modo-x"; set_state working; reset_notify
FAKE_FLAGS="attached,focused,UTF-8" hook done Claude
check mochila_avisa_con_foco "done 1" "$(state) $(notices)"
rm "$TMP/run/hypr-modo-x"

printf '#!/bin/sh\necho "$*" >>"$TMP/curl.log"; exit ${CURL_RC:-0}\n' >"$TMP/bin/curl"; chmod +x "$TMP/bin/curl"; export TMP
"$AGENT" push hola; check push_sin_configurar "1 no" "$? $([ -e "$TMP/curl.log" ] && echo si || echo no)"
mkdir -p "$TMP/config/tmux-agent"; : >"$TMP/config/tmux-agent/ntfy.curl"
"$AGENT" push hola; check push_llega "0 1" "$? $(grep -c -- '--data-binary hola' "$TMP/curl.log")"
CURL_RC=22 "$AGENT" push hola; check push_falla 22 $?
rm -r "$TMP/config/tmux-agent" "$TMP/bin/curl"

set_state working; reset_notify
hook blocked Claude
hook blocked Claude
check blocked_repetido_un_aviso 1 "$(notices)"

bad=0
for _ in 1 2 3 4 5 6 7 8 9 10; do
  set_state working; reset_notify
  hook blocked Claude &
  a=$!
  hook blocked Claude &
  b=$!
  wait "$a" "$b"
  [ "$(notices)" = 1 ] || bad=$((bad + 1))
done
check blocked_simultaneo_un_aviso:rondas_malas 0 "$bad"

set_state working; reset_notify
NOTIFY_SLEEP=10 hook blocked Claude
TMUX_PANE="$PANE" timeout 3 "$AGENT" working Claude </dev/null
check aviso_pendiente_no_bloquea:rc 0 $?
check aviso_pendiente_no_bloquea:estado working "$(state)"

# Dos esperas seguidas, incluso dentro del mismo segundo. Solo se retira la resuelta.
reset_notify
AVISO=51 FAKE_FLAGS="attached,focused,UTF-8" hook blocked Codex
check espera_con_foco 1 "$(notices)"
hook working Codex
AVISO=52 hook blocked Codex
sleep 1.5
check cierra_solo_el_aviso_anterior "51" "$(ls "$TMP"/cerrado-* | sed 's/.*-//')"
hook clear Codex
sleep 1.5
check cierra_al_limpiar si "$([ -f "$TMP/cerrado-52" ] && echo si)"

reset_notify
out=$(env -u TMUX_PANE "$AGENT" blocked Claude </dev/null 2>&1)
check sin_pane_no_hace_nada:rc 0 $?
check sin_pane_no_hace_nada:salida "" "$out"
check sin_pane_no_hace_nada:avisos 0 "$(notices)"

# --- Task 3: panel -----------------------------------------------------------
cp "$(command -v sleep)" "$TMP/bin/claude"
cp "$(command -v sleep)" "$TMP/bin/codex"

# new_pane <comando> [estado] [since] -> id del pane
new_pane() {
  local id
  id=$(t new-window -d -P -F '#{pane_id}' -t t: "$1")
  if [ -n "$2" ]; then
    t set-option -p -t "$id" @agent_pane_state "$2"
    t set-option -p -t "$id" @agent_name Claude
    t set-option -p -t "$id" @agent_since "$3"
  fi
  echo "$id"
}

t set-option -pu -t "$PANE" @agent_pane_state
now=$(date +%s)
p_idle=$(new_pane "$TMP/bin/claude 600" idle $((now - 10)))
p_work=$(new_pane "$TMP/bin/claude 600" working $((now - 125)))
p_done=$(new_pane "$TMP/bin/claude 600" done $((now - 7300)))
p_blk_old=$(new_pane "$TMP/bin/claude 600" blocked $((now - 500)))
p_blk_new=$(new_pane "$TMP/bin/claude 600" blocked $((now - 20)))
p_new=$(new_pane "$TMP/bin/codex 600")
p_stale=$(new_pane "bash --norc -c 'read -r _'" working $((now - 5)))
p_plain=$(new_pane "sleep 600")
sleep 0.5

out=$("$AGENT" list)
ids=$(printf '%s\n' "$out" | cut -f1 | tr '\n' ' ')
check list_ordena_por_urgencia "$p_blk_new $p_blk_old $p_done $p_work $p_idle $p_new " "$ids"
icons=$(printf '%s\n' "$out" | cut -f2 | awk '{print $1}' | tr '\n' ' ')
check list_ordena_por_urgencia:iconos '! ! ✓ ● ○ ? ' "$icons"
row() { printf '%s\n' "$out" | awk -F'\t' -v id="$1" '$1==id{print $2}'; }
check list_incluye_sin_estado 1 "$(row "$p_new" | grep -cE '^\? +Codex +t:[0-9]+\.[0-9]+ .* -$')"
check list_tiempo_minutos 1 "$(row "$p_work" | grep -cE ' 2m$')"
check list_tiempo_horas 1 "$(row "$p_done" | grep -cE ' 2h$')"
check list_omite_shell_con_estado_viejo 0 "$(printf '%s\n' "$out" | cut -f1 | grep -cx "$p_stale")"
check list_ignora_panes_normales 0 "$(printf '%s\n' "$out" | cut -f1 | grep -cx "$p_plain")"

fake_fzf() { # cuerpo del stub
  printf '#!/bin/sh\ncat >/dev/null\n%s\n' "$1" >"$TMP/bin/fzf"
  chmod +x "$TMP/bin/fzf"
}
active() { t display -p -t t: '#{pane_id}'; }
before=$(active)

fake_fzf 'exit 130'
"$AGENT" _pick "" >/dev/null 2>&1
check pick_esc_no_salta:rc 0 $?
check pick_esc_no_salta:pane "$before" "$(active)"

fake_fzf 'printf "%%999\tfila\n"'
"$AGENT" _pick "" >/dev/null 2>&1
check pick_pane_cerrado_no_falla:rc 0 $?
check pick_pane_cerrado_no_falla:pane "$before" "$(active)"

fake_fzf "printf '%s\\tfila\\n' '$p_done'"
"$AGENT" _pick "" >/dev/null 2>&1
check pick_salta:pane "$p_done" "$(active)"
check pick_salta:visto idle "$(t display -p -t "$p_done" '#{@agent_pane_state}')"

# El dibujo real (fzf de verdad) en un popup para una terminal de 176x36:
# el tiempo, última columna, tiene que verse.
rm -f "$TMP/bin/fzf"
t set-option -p -t "$p_work" @agent_since $(($(date +%s) - 125))
cat >"$TMP/bin/tmux-popup-size" <<'STUB'
#!/bin/sh
# Envoltorio: anota el tamaño pedido a display-popup en vez de abrirlo.
if [ "$1" = display-popup ]; then
  while [ $# -gt 0 ]; do
    case "$1" in -w) echo "w=${2%\%}" ;; -h) echo "h=${2%\%}" ;; esac
    shift
  done >"$TMP/popup.size"
  exit 0
fi
exec "$TMP/bin/tmux.real-stub" "$@"
STUB
mv "$TMP/bin/tmux" "$TMP/bin/tmux.real-stub"
mv "$TMP/bin/tmux-popup-size" "$TMP/bin/tmux"
chmod +x "$TMP/bin/tmux"
"$AGENT" panel "" >/dev/null 2>&1
mv "$TMP/bin/tmux.real-stub" "$TMP/bin/tmux"
. "$TMP/popup.size"
view=$(t new-window -d -P -F '#{pane_id}' -t t: "env PATH='$PATH' TMUX='$TMUX' '$AGENT' _pick ''; sleep 30")
t resize-window -t "$view" -x $((176 * w / 100 - 2)) -y $((36 * h / 100 - 2))
sleep 2
check panel_muestra_tiempo 1 "$(t capture-pane -p -t "$view" | grep -cE '● Claude .* 2m')"

# --- fin ---------------------------------------------------------------------
echo "fallos: $fails"
[ "$fails" -eq 0 ]
