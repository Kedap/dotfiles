# Hyprland fase 1: núcleo compartido + perfil caelestia — Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Dar en la máquina actual (CachyOS + caelestia) los atajos compartidos con
Dvorak, Bitwarden en Super+B con rofi y la configuración de caelestia versionada
en el repo, sin modificar el código de caelestia.

**Architecture:** `hypr/comun/` guarda la tabla única de atajos (tecla → acción),
el tema de rofi y sus scripts. `hypr/caelestia/` guarda los archivos de usuario de
caelestia (`hypr-user.lua`, `hypr-vars.lua`, `shell.json`), que se enlazan desde
`~/.config/caelestia/` con un script de instalación. Caelestia registra sus propios
atajos desde `hypr-vars.lua`. `hypr-user.lua` solo agrega las acciones nuevas
(foco y mover con d/r/t/n, Bitwarden).

**Tech Stack:** Hyprland 0.57 (config Lua 5.5), caelestia-shell, rofi ≥ 2.0
(Wayland), rbw, rofi-rbw, wtype, jq, bash, fish, tmux, kitty.

**Spec:** `docs/superpowers/specs/2026-12-22-hyprland-tres-perfiles-design.md`

**Fases siguientes (planes aparte, cuando esta termine):** 2) lab en CachyOS
(sesión SDDM, waybar, rofi completo, matugen, reposición de funciones de caelestia);
3) isla de notificaciones (eww + mako, ajuste `notificaciones = isla | tarjeta`);
4) lite en Fedora (laptop + input-remapper `superTeclas`, luego la PC del trabajo).

## Global Constraints

- Caelestia no se modifica: solo `~/.config/caelestia/{hypr-user.lua,hypr-vars.lua,shell.json}`. Nada bajo `~/.local/share/caelestia/` ni `/etc/xdg/quickshell/caelestia/`.
- Layout: global `kb_layout = "latam"`, `kb_variant = "dvorak"`. Teclados con Dvorak en firmware (en esta máquina: `foostan-corne-v4`, `foostan-corne-v4-keyboard`, `foostan-corne-v4-system-control`, `foostan-corne-v4-consumer-control`): `kb_layout = "latam"`, `kb_variant = ""`. Repetición 250/35 sin cambios.
- Atajos (spec, "Teclado Dvorak"): Super+D/R/T/N foco ← ↓ ↑ →; Ctrl+Super+D/R/T/N mover ventana ← ↓ ↑ →; Super+Shift+D comunicación; Super+Shift+R todo; Super+Return terminal; Super+Shift+N sidebar; Super+B Bitwarden. Lanzador sigue en Ctrl+Super+L.
- `launcher.vimKeybinds` no se activa.
- La URL del Vaultwarden y el email **no** se escriben en el repo: van solo en la config local de rbw (`rbw config set`).
- Un secreto escrito con Enter/Alt+1/2/3 nunca pasa por el portapapeles. Uno copiado con Alt+C no debe quedar en `cliphist list`.
- Tema de rofi: boceto B "riel de modos" (`.superpowers/brainstorm/38467-1797816727/content/rofi-refinado-v9.html`): ventana centrada, radio ~28 px, riel oscuro a la izquierda, filas de 2 líneas, selección en `primaryContainer`. En Bitwarden el acento es `tertiary`. Iconos de CaskaydiaCove Nerd Font Propo, texto en Rubik.
- Colores de rofi: de `~/.local/state/caelestia/scheme.json` (`.colours`, hex sin `#`).
- Ruta del repo: `${DOTFILES:-$HOME/Documentos/repos/dotfiles}` en todos los scripts y en Lua.
- Commits en la rama `feat/hyprland-perfiles`, nunca en `main`.

## Review Focus

- Teclado con Dvorak en firmware que recibe además `kb_variant = dvorak` ("doble Dvorak"): `hyprctl devices` debe mostrar variante vacía en los corne y `dvorak` en `at-translated-set-2-keyboard` (Task 3, step 6).
- Contraseña copiada con Alt+C que queda en el historial de cliphist (Task 5, step 7).
- Repo con `.` o `:` en el nombre: tmux rechaza ese nombre de sesión (Task 6, test `nombre_sesion`).
- Script de instalación corrido dos veces, o con un archivo real (no symlink) en el destino: no debe perder el archivo ni anidar respaldos (Task 2, tests de idempotencia y respaldo).
- Caelestia reescribe `shell.json` y rompe el symlink: comprobar después de reiniciar el shell (Task 7, step 5).

---

### Task 1: Tabla de atajos compartida

**Files:**
- Create: `hypr/comun/atajos.lua`
- Test: `tests/hypr-atajos.test.lua`

**Interfaces:**
- Produces:
  - `M.teclas`: lista de `{ tecla = "SUPER + D", accion = "foco_izq", flags = nil|table }`. Acciones de esta fase: `foco_izq, foco_abajo, foco_arriba, foco_der, mover_izq, mover_abajo, mover_arriba, mover_der, bitwarden, comunicacion, todo, terminal, notificaciones`, con las teclas de Global Constraints. Teclas en mayúscula, con el formato `"MOD + MOD + Tecla"` de caelestia.
  - `M.aplicar(acciones: table<string, any>, bind: function(tecla, accion_valor, flags)) -> integer`: llama a `bind` para cada entrada cuya acción esté en `acciones`; devuelve cuántas registró; ignora las que faltan.
  - `M.tecla(accion: string) -> string|nil`.

- [ ] **Step 0: Rama y commit del diseño**

```bash
git switch -c feat/hyprland-perfiles
git add docs/superpowers/specs/2026-12-22-hyprland-tres-perfiles-design.md docs/superpowers/plans/2026-12-22-hyprland-fase1-nucleo-caelestia.md PRODUCT.md .gitignore
git commit -m "docs(hypr): diseño de tres perfiles y plan de la fase 1"
```

- [ ] **Step 1: Escribir el test** `tests/hypr-atajos.test.lua` (Lua 5.5 puro, `package.path` apuntando a `hypr/comun/`):
  - `test_teclas_unicas`: ninguna tecla repetida tras normalizar (`gsub("%s+",""):lower()`).
  - `test_aplicar_subconjunto`: `aplicar({ foco_izq = "X", bitwarden = "Y" }, stub)` devuelve `2` y el stub recibió `("SUPER + D","X")` y `("SUPER + B","Y")`.
  - `test_tecla`: `tecla("comunicacion") == "SUPER + SHIFT + D"`, `tecla("terminal") == "SUPER + Return"`, `tecla("mover_der") == "CTRL + SUPER + N"`, `tecla("nada") == nil`.
  - Al final imprime `OK` y sale con 0; cualquier `assert` fallido sale con error.

- [ ] **Step 2: Correrlo y ver que falla**

Run: `lua tests/hypr-atajos.test.lua`
Expected: error `module 'atajos' not found`.

- [ ] **Step 3: Implementar `hypr/comun/atajos.lua`** con la interfaz de arriba. Sin dependencias de `hl`.

- [ ] **Step 4: Correr el test**

Run: `lua tests/hypr-atajos.test.lua`
Expected: `OK`

- [ ] **Step 5: Commit**

```bash
git add hypr/comun/atajos.lua tests/hypr-atajos.test.lua
git commit -m "feat(hypr): tabla de atajos compartida"
```

### Task 2: Archivos de caelestia al repo + instalación

**Files:**
- Create: `hypr/caelestia/hypr-user.lua` (copia de `~/.config/caelestia/hypr-user.lua`)
- Create: `hypr/caelestia/hypr-vars.lua` (copia de `~/.config/caelestia/hypr-vars.lua`)
- Create: `hypr/caelestia/shell.json` (copia de `~/.config/caelestia/shell.json`)
- Create: `hypr/comun/wallpaper.fish` (movido de `~/.config/caelestia/wallpaper-cycle.fish`)
- Create: `hypr/caelestia/instalar.sh`
- Create: `hypr/README.md`
- Delete: `caelestia/overwrites/` (formato `.conf` obsoleto); Modify: `caelestia/README.md` (apuntar a `hypr/README.md`)
- Test: `tests/hypr-instalar.test.sh`

**Interfaces:**
- Produces: `hypr/caelestia/instalar.sh [--home DIR]`. Para cada archivo de `hypr/caelestia/{hypr-user.lua,hypr-vars.lua,shell.json}` crea `DIR/.config/caelestia/<archivo>` como symlink al repo. Si el destino es un archivo real, antes lo mueve a `<archivo>.respaldo-YYYYmmdd-HHMMSS`. Si ya es el symlink correcto, no hace nada. `DIR` es `$HOME` por defecto. Sale con 0.
- `hypr-user.lua` llama al script de wallpaper por su ruta en el repo: `$DOTFILES/hypr/comun/wallpaper.fish ~/Wallpapers 10800`.

- [ ] **Step 1: Escribir `tests/hypr-instalar.test.sh`** (estilo de `tests/tmux-agent.test.sh`: `mktemp -d`, `trap` de limpieza, `fail()`):
  - `instala_symlinks`: con HOME temporal vacío, después de instalar los tres destinos son symlinks a `$ROOT/hypr/caelestia/...`.
  - `respalda_archivo_real`: un `shell.json` real con contenido `{"x":1}` queda en `shell.json.respaldo-*` con el mismo contenido, y el destino es un symlink.
  - `idempotente`: correrlo dos veces no crea respaldos nuevos (`ls *.respaldo-* | wc -l` no cambia).

- [ ] **Step 2: Correrlo y ver que falla**

Run: `bash tests/hypr-instalar.test.sh`
Expected: FAIL (`instalar.sh` no existe).

- [ ] **Step 3: Copiar los tres archivos de `~/.config/caelestia/` y el script de wallpaper al repo.** Ajustar en `hypr-user.lua` la ruta del wallpaper. Implementar `instalar.sh`.

- [ ] **Step 4: Correr el test**

Run: `bash tests/hypr-instalar.test.sh`
Expected: todas las pruebas OK, salida 0.

- [ ] **Step 5: Instalar en la máquina real y verificar**

Run: `hypr/caelestia/instalar.sh && ls -l ~/.config/caelestia/ && hyprctl reload && hyprctl configerrors`
Expected: tres symlinks al repo, tres `.respaldo-*`, y `configerrors` sin errores. El wallpaper sigue rotando (comprobar con `pgrep -fa wallpaper.fish`).

- [ ] **Step 6: Escribir `hypr/README.md`** con: los tres perfiles, cómo instalar el de caelestia, cómo volver atrás (borrar los symlinks y restaurar los `.respaldo-*`), y la convención `DOTFILES`. Quitar `caelestia/overwrites/` y dejar en `caelestia/README.md` un aviso que apunte a `hypr/README.md`.

- [ ] **Step 7: Commit**

```bash
git add hypr/caelestia hypr/comun/wallpaper.fish hypr/README.md tests/hypr-instalar.test.sh caelestia/
git commit -m "feat(hypr): versionar la config de usuario de caelestia con instalador"
```

### Task 3: Dvorak y atajos movidos en caelestia

**Files:**
- Modify: `hypr/caelestia/hypr-vars.lua`
- Modify: `hypr/caelestia/hypr-user.lua`
- Test: `tests/hypr-atajos.test.lua` (agregar casos)

**Interfaces:**
- Consumes: `atajos.tecla`, `atajos.aplicar` (Task 1).
- Produces: en `hypr-vars.lua`, `kbCommunicationWs = "SUPER + SHIFT + D"`, `kbTodoWs = "SUPER + SHIFT + R"`, `kbTerminal = "SUPER + Return"`, `kbShowSidebar = "SUPER + SHIFT + N"` (más lo que ya tenía: `terminal`, `browser`, `kbLauncher`).

- [ ] **Step 1: Agregar el test `test_vars_caelestia_coinciden`:** carga `hypr/caelestia/hypr-vars.lua` con `dofile` y verifica que `kbCommunicationWs == tecla("comunicacion")`, `kbTodoWs == tecla("todo")`, `kbTerminal == tecla("terminal")` y `kbShowSidebar == tecla("notificaciones")`.

- [ ] **Step 2: Correr y ver que falla**

Run: `lua tests/hypr-atajos.test.lua`
Expected: falla en `test_vars_caelestia_coinciden` (las variables no existen).

- [ ] **Step 3: Agregar las cuatro variables a `hypr-vars.lua`.**

- [ ] **Step 4: En `hypr-user.lua`:**
  - Agregar `$DOTFILES/hypr/comun/?.lua` a `package.path`.
  - En `hl.config.input`, poner `kb_layout = "latam"` y `kb_variant = "dvorak"`.
  - Agregar un `hl.device({ name = ..., kb_layout = "latam", kb_variant = "" })` para cada uno de los cuatro dispositivos corne de Global Constraints.
  - Llamar `require("atajos").aplicar(acciones, hl.bind)`. `acciones` lleva **solo** `foco_*` (`hl.dsp.focus({ direction = "left"|"down"|"up"|"right" })`), `mover_*` (`hl.dsp.window.move({ direction = ... })`) y `bitwarden` (`hl.dsp.exec_cmd(DOTFILES .. "/hypr/comun/rofi/bitwarden.sh")`). `comunicacion`, `todo`, `terminal` y `notificaciones` las registra caelestia desde sus variables, así que no se pasan aquí, para no registrarlas dos veces.
  - Antes de recargar, deja abierta una terminal con `git -C $DOTFILES diff` a mano, por si hace falta volver atrás.

- [ ] **Step 5: Correr el test**

Run: `lua tests/hypr-atajos.test.lua`
Expected: `OK`

- [ ] **Step 6: Verificar en vivo**

Run: `hyprctl reload && hyprctl configerrors && hyprctl devices -j | jq -r '.keyboards[] | "\(.name) \(.variant)"'`
Expected:
- `configerrors` no muestra errores.
- Los cuatro corne tienen variante vacía.
- `at-translated-set-2-keyboard` tiene `dvorak`.

A mano, con el usuario: en el corne se escribe igual que antes, Super+D/R/T/N mueve el foco, Super+Shift+D abre comunicación y Super+Return abre kitty. Si el teclado del corne cambia de símbolos, revertir `hypr-user.lua` y revisar los nombres de dispositivo.

- [ ] **Step 7: Commit**

```bash
git add hypr/caelestia tests/hypr-atajos.test.lua
git commit -m "feat(hypr): Dvorak por teclado y atajos d/r/t/n en caelestia"
```

### Task 4: Tema de rofi "riel de modos" con los colores de caelestia

**Files:**
- Create: `hypr/comun/rofi/colores.sh`
- Create: `hypr/comun/rofi/base.rasi` (aspecto común)
- Create: `hypr/comun/rofi/bitwarden.rasi`, `hypr/comun/rofi/proyectos.rasi` (importan `base.rasi`; riel estático con el modo activo resaltado)
- Test: `tests/hypr-rofi-colores.test.sh`, fixture `tests/fixtures/caelestia-scheme.json` (copia de las claves de `colours` del `scheme.json` actual)

**Interfaces:**
- Produces:
  - `colores.sh ENTRADA.json SALIDA.rasi`: escribe un bloque `* { ... }` con `primary`, `on-primary`, `primary-container`, `on-primary-container`, `secondary`, `tertiary`, `on-tertiary`, `tertiary-container`, `surface`, `surface-container`, `surface-container-high`, `surface-container-highest`, `on-surface`, `on-surface-variant`, `outline` y `outline-variant`, cada uno como `#rrggbb;`. Usa jq. Sale con 1 y un mensaje si falta la entrada.
  - `base.rasi` hace `@import "~/.cache/hypr-rofi/colores.rasi"`. Los scripts de las tasks 5 y 6 regeneran ese archivo con `colores.sh` cuando `scheme.json` es más nuevo.

- [ ] **Step 1: Escribir el test** `tests/hypr-rofi-colores.test.sh`:
  - `genera_colores`: con el fixture, la salida contiene `primary: #bfc1ff;`, `tertiary: #f4b2e2;` y `surface-container: #1f1f23;`.
  - `falla_sin_entrada`: con una ruta inexistente, sale con un código distinto de 0.

- [ ] **Step 2: Correr y ver que falla**

Run: `bash tests/hypr-rofi-colores.test.sh`
Expected: FAIL (no existe `colores.sh`).

- [ ] **Step 3: Implementar `colores.sh`, `base.rasi` y las dos variantes**, siguiendo el boceto B.
  - El riel es una caja vertical de `textbox` con los iconos de los modos. El modo activo usa `primary`; en `bitwarden.rasi` usa `tertiary`.
  - La lista usa `element-text` de dos líneas con markup (nombre en negrita y descripción en `outline`).
  - El prompt es el glifo de Pac-Man `U+F0BAF`.
  - Instalar rofi con `sudo pacman -S rofi` si falta, y comprobar `rofi -version` ≥ 2.0.

- [ ] **Step 4: Correr el test**

Run: `bash tests/hypr-rofi-colores.test.sh`
Expected: todo OK.

- [ ] **Step 5: Verificación visual**

Run: `mkdir -p ~/.cache/hypr-rofi && hypr/comun/rofi/colores.sh ~/.local/state/caelestia/scheme.json ~/.cache/hypr-rofi/colores.rasi && printf 'GitHub\nGitLab trabajo\n' | rofi -dmenu -theme hypr/comun/rofi/bitwarden.rasi` y una captura con `grim`.
Expected: compararla con el boceto B de Bitwarden (`rofi-refinado-v9.html`): riel a la izquierda con el icono de llave en rosa, buscador redondeado, selección en `tertiary-container`. Hacer como máximo dos rondas de ajuste.

- [ ] **Step 6: Commit**

```bash
git add hypr/comun/rofi tests/hypr-rofi-colores.test.sh tests/fixtures/caelestia-scheme.json
git commit -m "feat(hypr): tema de rofi riel de modos con colores de caelestia"
```

### Task 5: Bitwarden en Super+B

**Files:**
- Create: `hypr/comun/rofi/bitwarden.sh`
- Create: `hypr/comun/rofi/rofi-rbw.rc` (symlink desde `~/.config/rofi-rbw.rc`, agregado a `instalar.sh`)
- Modify: `hypr/caelestia/instalar.sh`, `hypr/README.md`

**Interfaces:**
- Consumes: `colores.sh` y `bitwarden.rasi` (Task 4); la acción `bitwarden` (Task 3).
- Produces: `bitwarden.sh` regenera los colores si hace falta y ejecuta `rofi-rbw`. Si la bóveda está bloqueada, deja que rbw pida la contraseña con pinentry gráfico.

- [ ] **Step 1: Instalar** `rbw rofi-rbw wtype pinentry` (pacman o paru). Verificar con `rofi-rbw --help` que existen `--keybindings`, `--clear-after`, `--selector-args` y `--typer`.

- [ ] **Step 2: Configurar rbw (lo hace el usuario; no va al repo):** `rbw config set email <su email>`, `rbw config set base_url <su servidor>`, `rbw config set lock_timeout 900` y `rbw config set pinentry pinentry-gnome3`. Después `rbw login` y `rbw sync`.

- [ ] **Step 3: Escribir `rofi-rbw.rc`** con:
  - `selector = rofi`, `typer = wtype`, `clipboarder = wl-copy`, `clear-after = 30`.
  - `selector-args` apuntando a `bitwarden.rasi`.
  - `keybindings = Alt+1:type:username, Alt+2:type:password, Alt+3:type:totp, Alt+c:copy:password`.
  - Acción por defecto (Enter): `type` con los objetivos `username`, `tab`, `password`.

  Revisar los nombres exactos de las opciones con `man rofi-rbw` de la versión instalada.

- [ ] **Step 4: Implementar `bitwarden.sh`.**
  - En `-mesg`, muestra "Desbloqueado · se bloquea en N min" o "Bloqueada". N = `lock_timeout` menos los minutos desde el último uso. El último uso lo guarda el script en `$XDG_RUNTIME_DIR/rbw-ultimo-uso`; marcar ese cálculo con un comentario `ponytail:` como aproximación.
  - Para saber si está desbloqueada, primero comprobar con `rbw help` qué comando lo dice (por ejemplo `rbw unlocked`).

- [ ] **Step 5: Agregar el symlink de `rofi-rbw.rc` a `instalar.sh`** y extender `tests/hypr-instalar.test.sh`. Correr `bash tests/hypr-instalar.test.sh` y comprobar que pasa.

- [ ] **Step 6: Verificar en vivo con el usuario:**
  - Super+B con la bóveda bloqueada: aparece pinentry gráfico.
  - Enter sobre una entrada con el foco en kitty: escribe usuario, Tab y contraseña.
  - Repetir en una app que no sea navegador, por ejemplo Thunderbird o WhatsApp.
  - Comprobar que `cliphist list | head -3` no contiene la contraseña.

- [ ] **Step 7: Revisar las fugas de Alt+C.**
  - Tras Alt+C, `cliphist list | head -3` no debe mostrar el secreto, y a los 30 s `wl-paste` debe estar vacío.
  - Si el secreto aparece en cliphist, usar un clipboarder propio que llame a `wl-copy` marcando el contenido como sensible. Antes, verificar qué marca respeta la versión instalada de cliphist. Volver a probar.

- [ ] **Step 8: Commit**

```bash
git add hypr/comun/rofi hypr/caelestia/instalar.sh hypr/README.md tests/hypr-instalar.test.sh
git commit -m "feat(hypr): Bitwarden en Super+B con rbw y rofi-rbw"
```

### Task 6: Selector de proyectos

**Files:**
- Create: `hypr/comun/rofi/proyectos.sh`
- Test: `tests/hypr-proyectos.test.sh`

**Interfaces:**
- Consumes: `proyectos.rasi` y `colores.sh` (Task 4).
- Produces:
  - `proyectos.sh --listar [DIR]`: imprime un nombre por línea de los directorios de primer nivel de `DIR` (por defecto `~/Documentos/repos`) que contienen `.git`, ordenados.
  - `proyectos.sh --nombre-sesion NOMBRE`: imprime el nombre con `.` y `:` cambiados por `_`.
  - Sin argumentos: muestra la lista en rofi y abre `kitty -e tmux new-session -A -s <nombre-sesion> -c <ruta>`.

- [ ] **Step 1: Escribir el test** con un `DIR` temporal que tenga `a/.git`, `b.c/.git` y `sin-git/`:
  - `--listar DIR` imprime exactamente `a` y `b.c`.
  - `--nombre-sesion "b.c"` imprime `b_c`.
  - `--nombre-sesion "x:y"` imprime `x_y`.

- [ ] **Step 2: Correr y ver que falla**

Run: `bash tests/hypr-proyectos.test.sh`
Expected: FAIL.

- [ ] **Step 3: Implementar `proyectos.sh`.**

- [ ] **Step 4: Correr el test**

Run: `bash tests/hypr-proyectos.test.sh`
Expected: OK.

- [ ] **Step 5: Verificar en vivo.** Elegir `dotfiles` abre kitty en una sesión de tmux `dotfiles`. Elegirlo otra vez entra a la misma sesión, sin crear otra.

- [ ] **Step 6: Commit**

```bash
git add hypr/comun/rofi/proyectos.sh tests/hypr-proyectos.test.sh
git commit -m "feat(hypr): selector de proyectos con tmux"
```

### Task 7: Lanzador de caelestia y ajustes de shell.json

**Files:**
- Modify: `hypr/caelestia/shell.json`
- Modify: `hypr/README.md`

**Interfaces:**
- Consumes: `bitwarden.sh` (Task 5), `proyectos.sh` (Task 6).

- [ ] **Step 1: Confirmar el formato de `launcher.actions`.** Los campos son `name`, `icon`, `description`, `command`, `enabled` y `dangerous`. Ver si `command` es una lista o un texto en el README o los ejemplos de caelestia-shell. Anotar también qué acciones trae de fábrica: abrir el lanzador, escribir el prefijo de acciones (`>`) y listarlas.

- [ ] **Step 2: Agregar a `shell.json`:**
  - `launcher.actions` con "Bitwarden" (`bitwarden.sh`), "Proyectos" (`proyectos.sh`) y "Bloquear bóveda" (`rbw lock`). Usar iconos de Material Symbols, como las acciones de caelestia.
  - `general.apps.terminal`, para que la terminal sea kitty.

- [ ] **Step 3: Verificar que no se perdieron las acciones de fábrica.** Recargar el shell con Ctrl+Super+Alt+R y escribir `>` en el lanzador. Deben aparecer las tres nuevas **y** las de fábrica que se anotaron en el step 1. Si faltan las de fábrica, copiarlas a `shell.json` desde los valores por defecto de caelestia-shell y volver a comprobar.

- [ ] **Step 4: Documentar en `hypr/README.md` el Pac-Man opcional, sin activarlo.** Explicar los campos `bar.workspaces.label`, `occupiedLabel` y `activeLabel`, con los glifos `U+F0BAF` (Pac-Man), `U+F02A0` (fantasma) y una bolita.

- [ ] **Step 5: Comprobar que el symlink sigue en pie.**
  - `ls -l ~/.config/caelestia/shell.json` debe seguir siendo un symlink después de reiniciar el shell y de cambiar el wallpaper desde caelestia.
  - Si se volvió un archivo real, quitar `shell.json` de `instalar.sh`: copiarlo una sola vez y anotar en el README cómo sincronizarlo con `diff` y `cp`. Ajustar el test de `instalar.sh` a eso.

- [ ] **Step 6: Commit**

```bash
git add hypr/caelestia/shell.json hypr/README.md
git commit -m "feat(hypr): acciones de Bitwarden y proyectos en el lanzador de caelestia"
```

### Task 8: Verificación final de la fase

- [ ] **Step 1: Correr todos los tests**

Run: `lua tests/hypr-atajos.test.lua && for t in tests/hypr-*.test.sh; do bash "$t" || exit 1; done`
Expected: todos pasan.

- [ ] **Step 2: Revisar la configuración y los cambios**
  - `hyprctl configerrors` no muestra errores.
  - `git -C ~/.local/share/caelestia status --short` es igual que antes de empezar (caelestia no se tocó).

- [ ] **Step 3: Recorrer con el usuario la lista de la spec que aplica a esta fase:** Super+B en kitty y en otra app, sin fugas a cliphist; Dvorak por teclado; atajos movidos; acciones del lanzador; proyectos.
