# tmux-agent: soporte real para Codex y panel de agentes

Fecha: 2026-11-28. Tamaño: cambio pequeño. Estado: aprobado en la conversación.

## Intención
Recibir avisos y ver el estado de todos los agentes (Claude, Codex, pi) y saltar
entre ellos desde tmux, como se hace con `prefix+f` y `prefix+g`.

## Metas
- Codex reporta sus estados en el pane correcto.
- Panel en `prefix+a`: popup fzf con vista previa; Enter salta, Esc cierra.
  Orden: espera respuesta (!), terminó (✓), trabajando (●), inactivo.
  Muestra agente, sesión:ventana.pane, título y tiempo en el estado.
  Incluye Claude/Codex abiertos sin estado reportado, marcados `?`.
- El salto al agente más urgente pasa de `prefix+a` a `prefix+A`.
- Avisar si la terminal no tiene el foco, aunque el pane del agente esté activo;
  al recuperar el foco, un "terminó" visible pasa a inactivo.
- Un solo aviso cuando varios hooks reportan el mismo "espera respuesta".

## No metas
Adivinar el pane de Codex; acciones en el panel distintas de saltar (matar, enviar
texto); cambiar otras partes de la configuración de tmux, Claude o Codex.

## Causa raíz (verificada)
Los hooks de Codex los ejecuta el daemon `codex app-server`, que no tiene
`TMUX_PANE`: 128 de 128 eventos de Codex en el log llegaron sin pane.
Con `codex --no-daemon` (0.172.0) llegaron con el pane correcto.

## Enfoques
- **A (elegido):** función de fish que añade `--no-daemon` dentro de tmux.
  Determinista y probado. Se pierden las funciones que dependan del daemon; solo
  aplica a Codex abierto desde fish; los ya abiertos deben reiniciarse.
- **B:** mantener el daemon y deducir el pane por el directorio. Falla con dos
  Codex en la misma carpeta y el contenido del hook no está verificado.

## Restricciones
- `home/` en el repo es una copia, no enlaces: actualizar repo e instalación.
- `.tmux.conf` existe en la raíz y en `home/`; ambos deben quedar iguales.
- No detener el daemon ni las sesiones abiertas del usuario.
- `~/.claude/settings.json` y `~/.codex/hooks.json` instalados difieren del repo
  en cosas ajenas: no sincronizarlos.

## A criterio de quien implementa
Dónde guardar la función de fish en el repo; qué subcomandos de codex reciben
`--no-daemon` (comprobarlo con la CLI); formato exacto de las filas.
