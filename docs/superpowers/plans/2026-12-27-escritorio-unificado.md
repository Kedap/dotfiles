# Escritorio unificado: plan de implementación

> **Para agentes:** se ejecuta en la misma sesión con superpowers:executing-plans, tarea por tarea.

**Goal:** instalar un equipo con una orden y atender red, energía, agentes y reuniones desde la isla.

**Architecture:** `maquinas/NOMBRE.lua` (dotfiles) se enlaza como `~/.config/hypr-shell/maquina.lua` y lo lee
`shell/equipo.lua` (hyprd4n). Los paneles nuevos son archivos QML propios que piden JSON a scripts de
`shell/bin`; los scripts se prueban solos, sin Quickshell. `install.sh` llama a los instaladores de hyprd4n.

**Tech Stack:** Bash, jq, Lua, QML (Quickshell 0.3), Python 3 con `dateutil`, tmux, GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-27-escritorio-unificado-design.md`

## Global Constraints

- Comentarios, mensajes y nombres en español; sin rutas absolutas; una prueba en `tests/` por cambio.
- Nada privado en el repo: IP, correos, tema de ntfy, títulos de reuniones.
- Solo la agenda consulta en segundo plano (cada 60 s). Los paneles leen solo mientras están abiertos.
- Lo que falte instalado no impide que arranque la sesión ni deja controles muertos a la vista.
- Pruebas visuales en hyprghost. No bloquear, suspender ni cambiar la red o el fondo de la sesión en uso.
- Un commit por parte y repo: primero hyprd4n, luego dotfiles con la referencia.

## Review Focus

1. Base de Thunderbird ausente, bloqueada o de otra versión: sin reunión y sin errores en pantalla.
2. Reuniones que se repiten, movidas, canceladas o de todo el día: solo sale la próxima ocurrencia real.
3. Enlace de una invitación ajena: solo `https` y dominios de videollamada; nunca pasa por un shell.
4. Título de pane, rama o ruta con tabuladores, comillas o `<b>`: se ve tal cual y el JSON es válido.
5. `install.sh` repetido, o con archivos reales en el destino: respalda una vez y no duplica nada.

---

### Task 1: Configuración por equipo

**Files:** crear `hypr/shell/equipo.lua`, `maquinas/{laptop,trabajo,externo}.lua`; modificar
`hypr/shell/{lab,lite,nucleo}.lua`, `hypr/shell/bin/isla.sh`; prueba `hypr/tests/lab.test.lua`.
Quitar `home/.config/hypr-shell/lite-local.lua` cuando la laptop use `maquina.lua`.

**Produces:** `require("equipo")() -> tabla`: `maquina.lua`; si no existe, `lite-local.lua`; si no, `{}`.
Claves: `perfil`, `distro`, `navegador`, `editor`, `monitores` (lista para `hl.monitor`), `teclado`,
`teclados` (nombre → distribución), `kitty_tema`, `kitty_config_perfil`, `animaciones`
(`"completas"|"cortas"|false`), `isla`, `isla_avisos_fijos`. `isla` llega a `isla.sh` como `HYPR_ISLA=si|no`;
la elección manual en `~/.config/hypr-shell/isla` gana.

- [ ] Pruebas `equipo_maquina_gana`, `equipo_monitores`, `equipo_animaciones`, `equipo_en_lab`; ver que fallan
- [ ] Implementar; `lua tests/lab.test.lua` y `--verify-config` de los dos perfiles
- [ ] Commit

### Task 2: Mochila única

**Files:** modificar `hypr/bin/{mochila-mode,tmux-agent}`, `hypr/shell/bin/modo.sh`,
`hypr/tests/{mochila,tmux-agent}.test.sh`, `hypr/README.md`, `docs/mochila-mode.md`; no subir la unidad systemd.

**Produces:** `mochila-mode on|off|status|topic|test`. Con Hyprland abierto, `on` llama a `modo.sh mochila` en esa
sesión; sin él, inhibe con `systemd-run`. Único tema: `~/.config/tmux-agent/ntfy.curl` (600).
`mochila-mode topic` migra `~/.config/mochila-mode/topic` y no imprime el tema salvo que se pida en una terminal.

- [ ] Pruebas `mochila_un_solo_aviso`, `migra_tema`, `on_usa_la_sesion`; ver que fallan
- [ ] Implementar, probar, quitar IP y usuario de la guía, commit

### Task 3: Agentes

**Files:** crear `hypr/shell/quickshell/PanelAgentes.qml`; modificar `hypr/shell/bin/agentes.sh`,
`hypr/bin/tmux-agent`, `isla.qml`, `VentanaIsla.qml`, `comun/atajos.lua`, `nucleo.lua`, `config-isla.jsonc`;
prueba `hypr/tests/barra.test.sh`.

**Produces:** `agentes.sh lista` → `[{pane,estado,agente,proyecto,rama,desde,titulo}]` por urgencia;
`agentes.sh ver PANE` → últimas 12 líneas; `agentes.sh ir [PANE]`; `agentes.sh fantasmas` →
`[{nombre,imagen}]`. IPC `isla agentes`. Atajo `SUPER + I`.

- [ ] Pruebas de lista vacía, orden, rama, nombre raro y pane cerrado; ver que fallan
- [ ] Implementar script y panel (↑↓ elige, Enter salta, Escape cierra); captura en hyprghost; commit

### Task 4: Centro de control

**Files:** crear `hypr/shell/bin/controles.sh`, `hypr/shell/quickshell/Interruptores.qml`,
`hypr/tests/controles.test.sh`; modificar `isla.qml`, `VentanaIsla.qml`.

**Produces:** `controles.sh estado` → `{wifi,bluetooth,nocturna,mochila,energia,perfiles,fondos}`, con `null` en
lo que no exista; `controles.sh alternar wifi|bluetooth|nocturna|mochila`; `controles.sh energia PERFIL`;
`controles.sh fondo IMAGEN`. Salida de audio con `Pipewire.preferredDefaultAudioSink`.

- [ ] Pruebas con órdenes falsas, también sin hardware y con argumentos no válidos; ver que fallan
- [ ] Implementar; Tab recorre todo; captura en hyprghost con órdenes falsas; commit

### Task 5: Agenda

**Files:** crear `hypr/shell/bin/proxima.py`, `hypr/tests/proxima.test.py`; modificar `isla.qml`, `VentanaIsla.qml`.

**Produces:** `proxima.py` → `{titulo,inicio,fin,enlace}` o `null` (próximas 12 h, o en curso);
`proxima.py abrir` abre el enlace. Copia `cache.sqlite` y su WAL a un directorio temporal 700 y lee la copia.

- [ ] Pruebas con una base de esquema 23 creada en la prueba: Review Focus 1, 2 y 3; ver que fallan
- [ ] Implementar; se muestra desde 60 min antes; captura en hyprghost con datos inventados; commit

### Task 6: Instalador

**Files:** crear `install.sh`, `tests/install.test.sh`; modificar `README.md`, `BACKUP.md`, `backup-inventory.json`.

**Produces:** `install.sh --maquina laptop|trabajo|externo [--perfil lab|lite] [--simular|--revisar]`.
hyprghost se baja de su publicación con SHA-256 fijo.

- [ ] Pruebas con `HOME` temporal y órdenes falsas: simular no escribe, repetir no cambia, respaldo, revisar da 1; ver que fallan
- [ ] Implementar; `--simular` y `--revisar` en esta laptop; commit

### Task 7: Pruebas en GitHub

**Files:** crear `.github/workflows/pruebas.yml` en los dos repos.

- [ ] Ejecutar en contenedor Fedora las pruebas sin sesión gráfica; push; confirmar que terminan en verde
