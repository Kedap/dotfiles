# tmux-agent: Codex y panel de agentes. Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Que Codex reporte sus estados, que los avisos sean fiables y que `prefix+a` abra un panel para saltar entre agentes.

**Architecture:** Una función de fish añade `--no-daemon` a Codex dentro de tmux. `home/.local/bin/tmux-agent` gana detección de foco, deduplicado de avisos y el panel (popup con fzf).

**Tech Stack:** bash, fish, tmux 3.8, fzf 0.75, Codex CLI 0.172.0.

**Spec:** `docs/superpowers/specs/2026-11-28-tmux-agentes-codex-panel-design.md`

## Global Constraints

- `prefix+a` abre el panel; `prefix+A` salta al agente más urgente.
- Orden: `!` blocked, `✓` done, `●` working, idle (icono `○`), sin estado `?`.
- `tmux-agent` no imprime en stdout desde los hooks (solo `list` y `_pick` usan la terminal).
- `home/` es copia: se instala al final. `.tmux.conf` y `home/.tmux.conf` quedan idénticos.
- No detener el daemon de Codex ni las sesiones abiertas.
- No tocar `settings.json` ni `hooks.json`.
- Sin commits salvo que el usuario los pida.
- Las pruebas usan un servidor tmux aislado (`tmux -L tmux-agent-test -f /dev/null`).

## Review Focus

1. Un agente muere sin `SessionEnd` y el pane vuelve al shell: no debe salir en el panel.
2. Dos hooks `blocked` simultáneos: exactamente un aviso.
3. Un aviso sin responder no debe bloquear los hooks siguientes (el candado no se hereda).
4. `codex exec`, `codex --no-daemon` o `codex --remote ...`: no se añade ni duplica la opción.
5. Esc en el panel, o el pane elegido ya se cerró: no salta y no falla.

---

### Task 1: Función de fish para Codex

**Files:**
- Create: `fish/functions/codex.fish`
- Test: `tests/codex-fish.test.fish`

**Interfaces:**
- Produces: función `codex` que llama a `command codex [--no-daemon] $argv`.

- [ ] **Step 1: Escribir la prueba que falla.** Un ejecutable falso `codex` en un directorio temporal al frente de `PATH` imprime sus argumentos. La prueba hace `source` de la función y compara la salida exacta; sale con código 1 si algún caso falla.

| `TMUX` | argumentos | salida esperada |
|---|---|---|
| definido | (ninguno) | `--no-daemon` |
| definido | `hola mundo` (un solo argumento) | `--no-daemon hola mundo` |
| definido | `-m x` | `--no-daemon -m x` |
| definido | `resume --last` | `--no-daemon resume --last` |
| definido | `fork` | `--no-daemon fork` |
| definido | `exec ls` | `exec ls` |
| definido | `login status` | `login status` |
| definido | `--no-daemon resume` | `--no-daemon resume` |
| definido | `resume --no-daemon` | `resume --no-daemon` |
| definido | `--remote unix://` | `--remote unix://` |
| sin definir | `resume` | `resume` |

- [ ] **Step 2:** `fish tests/codex-fish.test.fish` debe fallar (no existe la función).
- [ ] **Step 3: Implementar `function codex --wraps=codex`.** Pasa sin cambios si `TMUX` no está definido, si `$argv` contiene `--no-daemon`, `--remote` o `--remote=*`, o si `$argv[1]` es uno de: `agents exec e review login logout mcp plugin app-server remote-control completion update doctor sandbox debug apply a queue archive delete migrate-rollouts migrate-nfs-db unarchive cloud exec-server features help`.
- [ ] **Step 4:** `fish tests/codex-fish.test.fish` pasa los 11 casos.

### Task 2: Avisos fiables (foco y duplicados)

**Files:**
- Modify: `home/.local/bin/tmux-agent`
- Modify: `home/.tmux.conf`, `.tmux.conf` (bloque "Indicador de agentes")
- Test: `tests/tmux-agent.test.sh`

**Interfaces:**
- Produces: `is_viewing <pane>` (código 0 solo si el pane y su ventana están activos y algún cliente de su sesión tiene el flag `focused`).
- Produces: arnés de prueba reutilizable por la Task 3: servidor aislado, `TMUX="$socket,0,0"`, `XDG_CACHE_HOME` temporal y, al frente de `PATH`, stubs de `notify-send` (anota cada llamada en `$TMP/notify.log`; duerme `${NOTIFY_SLEEP:-0}` s), de `paplay`, y un envoltorio de `tmux` que responde `list-clients` con `$FAKE_FLAGS` y delega todo lo demás al tmux real.

- [ ] **Step 1: Escribir las pruebas que fallan.** El script de prueba termina matando el servidor aislado (`trap`).
  - `done_sin_foco_avisa`: pane activo, `FAKE_FLAGS=attached,UTF-8`, `done Claude` → estado `done`, 1 línea en `notify.log`.
  - `done_con_foco_queda_idle`: `FAKE_FLAGS=attached,focused,UTF-8` → estado `idle`, 0 avisos.
  - `blocked_repetido_un_aviso`: dos `blocked Claude` seguidos sin foco → 1 aviso.
  - `blocked_simultaneo_un_aviso`: dos en paralelo con `&` y `wait`, repetido 10 veces partiendo de `working` → siempre 1 aviso por ronda.
  - `aviso_pendiente_no_bloquea`: con `NOTIFY_SLEEP=10`, `blocked` y luego `timeout 3 tmux-agent working Claude` → código 0 y estado `working`.
  - `sin_pane_no_hace_nada`: sin `TMUX_PANE` → código 0, sin salida y sin avisos.
- [ ] **Step 2:** `bash tests/tmux-agent.test.sh` debe fallar en `done_con_foco_queda_idle` (el código actual ignora `FAKE_FLAGS`) y en los dos casos de `blocked` duplicado. `done_sin_foco_avisa` ya pasa en un servidor sin clientes: es la protección contra regresiones.
- [ ] **Step 3: Implementar.** `is_viewing` reemplaza el cálculo actual de `viewing`. Para deduplicar: `flock` sobre `${XDG_CACHE_HOME:-$HOME/.cache}/tmux-agent.lock` en el descriptor 9 alrededor de leer, comparar y escribir el estado; salir si el estado nuevo es `blocked` y ya era `blocked`. Lanzar `_notify` con `9>&-`.
- [ ] **Step 4:** En ambos `.tmux.conf` añadir `set -g focus-events on` y `set-hook -g client-focus-in 'run-shell -b "~/.local/bin/tmux-agent seen #{pane_id}"'`.
- [ ] **Step 5:** `bash tests/tmux-agent.test.sh` pasa todo; `cmp .tmux.conf home/.tmux.conf` sin salida.

### Task 3: Panel de agentes

**Files:**
- Modify: `home/.local/bin/tmux-agent`
- Modify: `home/.tmux.conf`, `.tmux.conf`
- Test: `tests/tmux-agent.test.sh`

**Interfaces:**
- Consumes: el arnés de la Task 2.
- Produces:
  - `tmux-agent list`: una fila por agente, `<pane_id>\t<icono> <nombre> <sesión:ventana.pane> <título, máx. 40> <tiempo>`; tiempo como `45s`, `2m`, `3h` o `-`.
  - `tmux-agent panel <client_tty>`: si `list` está vacío muestra `No hay agentes abiertos`; si no, abre `display-popup -c <client_tty> -w 62% -h 38% -E` con `_pick <client_tty>`.
  - `tmux-agent _pick <client_tty>`: fzf sobre `list` (`--delimiter` tab, `--with-nth=2..`, `--preview 'tmux capture-pane -ep -t {1}'`, `--preview-window=follow`) y salta al elegido.
  - `jump <pane> [client_tty]`: usa `switch-client -c` cuando recibe cliente.

- [ ] **Step 1: Escribir las pruebas que fallan.** Los agentes falsos son copias de `sleep` llamadas `claude` y `codex`, para que `pane_current_command` coincida.
  - `list_ordena_por_urgencia`: panes en `idle`, `working`, `done`, `blocked` → los iconos salen en orden `!`, `✓`, `●`, `○`; dentro del mismo estado, primero el `@agent_since` más reciente.
  - `list_incluye_sin_estado`: pane que ejecuta `codex` sin opciones `@agent_*` → fila con `?` y `Codex`, al final.
  - `list_omite_shell_con_estado_viejo`: pane en `bash` con `@agent_pane_state=working` → no aparece.
  - `list_ignora_panes_normales`: pane sin agente ni estado → no aparece.
  - `pick_esc_no_salta`: stub de `fzf` que sale con 130 → código 0, el pane activo no cambia.
  - `pick_pane_cerrado_no_falla`: stub que devuelve la fila de `%999` → código 0, el pane activo no cambia.
  - `pick_salta`: stub que devuelve la fila de otro pane → ese pane queda activo.
- [ ] **Step 2:** Ejecutar y comprobar que fallan porque `list` y `_pick` no existen.
- [ ] **Step 3: Implementar.** Omitir panes cuyo comando sea `bash`, `fish`, `zsh` o `sh`. Leer `list-panes -a` con `IFS='|'` y el título como último campo. Mover `exec >/dev/null 2>&1` para que no afecte a `list` ni a `_pick` (fzf dibuja por stderr). Actualizar el comentario de uso del encabezado.
- [ ] **Step 4:** En ambos `.tmux.conf`: `bind a run-shell -b "~/.local/bin/tmux-agent panel '#{client_tty}'"` y `bind A run-shell -b "~/.local/bin/tmux-agent next"`, con sus comentarios.
- [ ] **Step 5:** `bash tests/tmux-agent.test.sh` pasa todo; `cmp .tmux.conf home/.tmux.conf` sin salida.

### Task 4: Instalar y comprobar en vivo

**Files:**
- Modify: `~/.local/bin/tmux-agent`, `~/.tmux.conf`, `~/.config/fish/functions/codex.fish`

- [ ] **Step 1:** Antes de copiar, comparar cada archivo instalado con `git show HEAD:<ruta>`; si difiere, detenerse y avisar. `codex.fish` no debe existir.
- [ ] **Step 2:** Copiar los tres archivos y ejecutar `tmux source-file ~/.tmux.conf`.
- [ ] **Step 3:** `tmux list-keys -T prefix` muestra `a` → `panel` y `A` → `next`; `tmux show-hooks -g` muestra `client-focus-in`; `fish -c 'type codex'` muestra la función.
- [ ] **Step 4:** En una sesión tmux temporal con fish, lanzar `codex -s read-only 'Responde únicamente: ok'`; el log debe registrar `arg=Codex` con ese pane y `tmux-agent list` debe incluirlo. Cerrar la sesión temporal.
- [ ] **Step 5: Comprobación del usuario:** abrir el panel con `<space>a`; cambiar a otra aplicación mientras un agente termina y confirmar que llega el aviso y que el `✓` se limpia al volver; reiniciar los Codex que ya estaban abiertos.
