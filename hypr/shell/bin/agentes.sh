#!/usr/bin/env bash
# Módulo de la barra: agentes de tmux (Claude, Codex, pi) que esperan respuesta.
# El estado lo escribe home/.local/bin/tmux-agent en cada pane.
# Uso: agentes.sh       imprime el JSON del módulo; sin texto, la barra lo oculta
#      agentes.sh ir    salta al agente que espera y enfoca la terminal
if [ "${1:-}" = ir ]; then
  "$(dirname "$(readlink -f "$0")")/../../../home/.local/bin/tmux-agent" next
  exec hyprctl dispatch 'hl.dsp.focus({ window = "class:^(kitty)$" })' >/dev/null
fi

tmux list-panes -a -F '#{@agent_pane_state} #{@agent_name}' 2>/dev/null |
  jq -Rnc '[inputs | select(startswith("blocked ")) | ltrimstr("blocked ") | @html] |
    { text: (if length == 0 then "" elif length == 1 then "󰚩 \(.[0]) espera" else "󰚩 \(length) esperan" end),
      tooltip: join("\n"), class: "espera" }'
