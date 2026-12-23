# Hyprland fase 2: riel clicable y perfil lab — Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Que un clic en los iconos del riel de rofi cambie de modo (también en
caelestia) y tener el perfil lab como sesión propia de SDDM, usable todo el día.

**Architecture:** Cada modo de rofi es un script que termina con 20–25 cuando se
hace clic en un icono del riel; `menu.sh` lee ese código y abre el modo elegido.
El lab es una configuración Lua aparte (`hypr/shell/lab.lua` → `nucleo.lua`) que
no toca `~/.config/hypr`. matugen genera todos sus colores en `~/.cache/hypr-shell/`.

**Tech Stack:** Hyprland 0.57 (Lua 5.5), rofi 2.1, waybar 0.16, mako 1.11,
matugen 4.2, swaybg, hyprlock 0.9, hypridle 0.1, grim/slurp, cliphist, qalc,
python-gobject, bash, fish.

**Spec:** `docs/superpowers/specs/2026-12-22-hyprland-tres-perfiles-design.md`

**Fuera de esta fase:** isla de eww, animación de notificaciones y no molestar
(fase 3); `lite.lua` y Fedora (fase 4); grabar pantalla (opcional en el diseño,
no se hace); mostrar cuánto falta para que la
bóveda se bloquee (rbw no expone ese dato). Mientras llega la isla, el centro de la barra es el reloj de waybar
y las notificaciones son las tarjetas de mako, que es el ajuste
`notificaciones = "tarjeta"` del diseño.

## Global Constraints

- No se modifica nada bajo `~/.config/hypr`, `~/.local/share/caelestia/` ni `/etc/xdg/quickshell/caelestia/`. Los tres archivos de `~/.config/caelestia/` son symlinks al repo: editar `hypr/caelestia/*` cambia la sesión en uso al momento.
- Al salir del lab y entrar a caelestia, todo debe estar igual que antes.
- `functions.lua` de caelestia es GPL-3.0: los special workspaces se escriben de cero.
- La URL del Vaultwarden y el correo no se escriben en el repo. Las pruebas usan bóveda, tmux y portapapeles simulados, nunca los reales.
- Un secreto no debe quedar en `cliphist list` ni copiarse o escribirse sin que el usuario haya elegido una fila visible.
- Ruta del repo: `${DOTFILES:-$HOME/Documentos/repos/dotfiles}`.
- Layout: `latam` + `dvorak`; los cuatro `foostan-corne-v4*` con `latam` sin variante; `resolve_binds_by_sym = true`; repetición 250/35.
- Iconos de CaskaydiaCove Nerd Font Propo; texto en Rubik. Barra: `surfaceContainer` al 92 %, radio completo, sombra neutra.
- El perfil se elige por archivo de entrada, no por hostname ni distro.
- Rama `feat/hyprland-lab` desde `main`; no se hace push sin pedirlo.

## Comprobado antes de escribir este plan

- `button-NOMBRE` con `action: "kb-custom-11"` cierra rofi con código 20 con un solo clic, en modo dmenu. En rasi, cada propiedad con comillas va en su propia línea.
- `rofi -show drun` ignora `kb-custom-*`: el modo apps tiene que ser una lista propia con `-dmenu`. Con Gio son 133 apps en 0,3 s, con iconos y dos líneas.
- Con `-no-custom`, el riel no responde cuando la búsqueda no tiene resultados. Sin él sí responde, y Enter devuelve el índice `-1`.
- rofi-rbw 1.7 usa el código como índice: 20 daría `IndexError`. Con código 1 cancela en silencio.
- `Hyprland --verify-config -c ARCHIVO` valida sin abrir sesión. Un Hyprland anidado con `dbus-run-session` funciona y se captura con `grim`.
- waybar 0.16 traduce el clic en un workspace a la sintaxis Lua de Hyprland (leído en su código, falta probarlo).

## Review Focus

1. **Salir del lab con el ciclo de wallpaper en marcha:** no debe sobrevivir y pintar su fondo encima de caelestia (Tarea 6).
2. **Enter o un atajo sin resultados en Bitwarden:** no copia ni escribe nada (Tarea 1; en la fase 1 era un fallo crítico).
3. **Colores al cambiar de perfil:** rofi usa los del perfil actual aunque el archivo del otro sea más reciente (Tarea 1).
4. **App, ventana o entrada del portapapeles con `&`, `<`, comillas o saltos de línea:** se ve bien y se elige la correcta (Tareas 2, 3 y 7).
5. **Falta un programa (waybar, matugen…) o el wallpaper no se puede leer:** la sesión arranca igual, con atajos y terminal (Tareas 4 y 6).

## Archivos

```
hypr/comun/atajos.lua            + acciones del lab
hypr/comun/wallpaper.fish        + comando configurable; termina con su sesión
hypr/comun/rofi/menu.sh          abre un modo y sigue los clics del riel
hypr/comun/rofi/comun.sh         funciones que comparten los modos
hypr/comun/rofi/{apps.py,calc.sh,emoji.sh,emoji.tsv,portapapeles.sh,sesion.sh,notificaciones.sh}
hypr/comun/rofi/{bitwarden.sh,proyectos.sh,filas/rofi,base.rasi}   cambian
hypr/shell/lab.lua               entrada: perfil lab
hypr/shell/nucleo.lua            aspecto, teclado, acciones, reglas, arranque
hypr/shell/especiales.lua        special workspaces y cálculo de grupos
hypr/shell/bin/{arranque.sh,fondo.sh,agentes.sh,boveda.sh,whatsapp.sh}
hypr/shell/matugen/config.toml   y plantillas: esquema.json, colores.lua, waybar.css, mako.conf, hyprlock.conf
hypr/shell/waybar/config.jsonc
hypr/shell/hypridle.conf
hypr/sesiones/hyprland-lab.desktop
```

`hypr/comun/reglas.lua` del diseño no se crea: las reglas solo las usa `nucleo.lua`.

---

### Task 1: Riel clicable en Bitwarden y Proyectos

**Files:**
- Create: `hypr/comun/rofi/menu.sh`, `hypr/comun/rofi/comun.sh`, `tests/hypr-menu.test.sh`
- Modify: `hypr/comun/rofi/{base.rasi,bitwarden.rasi,proyectos.rasi,bitwarden.sh,proyectos.sh,filas/rofi}`, `hypr/caelestia/hypr-user.lua`, `hypr/caelestia/shell.json`
- Test: `tests/hypr-menu.test.sh`, `tests/hypr-bitwarden.test.sh`, `tests/hypr-proyectos.test.sh`

**Interfaces:**
- Produces: `menu.sh MODO`, con MODO = `apps|proyectos|calc|emoji|bitwarden|portapapeles|sesion|notificaciones`. Ejecuta el script del modo; si sale con 20–25 abre, en ese orden, uno de los seis primeros; con cualquier otro código termina con él.
- Produces: `comun.sh` (se carga con `source`): `preparar_colores` y `elegir TEMA ARGS…`, que lee las filas por stdin, imprime el índice y devuelve el código de rofi. Si el índice es `-1` y el código es menor que 20, no imprime nada y devuelve 1.
- Produces: variable `HYPR_ESQUEMA` (por defecto `~/.local/state/caelestia/scheme.json`).

- [ ] **Step 1: Escribir las pruebas** con un `rofi` falso que lee su código y su salida de variables:
  - `clic_cambia_de_modo`: el primer rofi sale con 24 y el segundo con 1; se abrieron `proyectos` y después `bitwarden`.
  - `escape_termina`: código 1 → una sola apertura.
  - `modo_desconocido`: `menu.sh nada` sale con 2 y escribe en stderr.
  - `riel_en_bitwarden`: `filas/rofi` recibe 24 de rofi, sale con 1 y `bitwarden.sh` termina con 24.
  - `sin_resultado_no_elige`: `filas/rofi` recibe `-1` con códigos 0, 10, 11, 12 y 13; en los cinco casos sale con 1 y stdout vacío. Sustituye a la prueba de `-no-custom`.
  - `atajos_de_rbw_intactos`: con índice `3` y código 13, sale con 13 e imprime `3`.
  - `colores_del_perfil_actual`: `colores.rasi` más reciente que el esquema y con otro color → después de abrir, tiene el color de `HYPR_ESQUEMA`.
  - `caelestia_usa_menu`: `hypr-user.lua` y `shell.json` llaman a `menu.sh bitwarden` y `menu.sh proyectos`.
- [ ] **Step 2: Correrlas.** Run: `for t in menu bitwarden proyectos; do bash tests/hypr-$t.test.sh; done` — Expected: FAIL en las nuevas.
- [ ] **Step 3: Implementar.**
  - `base.rasi`: los seis `textbox-*` del riel pasan a `button-*`, con `cursor: pointer` y `action` de `kb-custom-11` (apps) a `kb-custom-16` (portapapeles), en el orden apps, proyectos, calc, emoji, bitwarden, portapapeles.
  - `filas/rofi`: quita `-no-custom`, captura salida y código. Con 20–25 escribe el código en el archivo `$RIEL` y sale con 1.
  - `bitwarden.sh`: ya no usa `exec`; crea `$RIEL` con `mktemp`, lo borra al salir y termina con el código que contenga.
  - `preparar_colores` regenera siempre (sin comparar fechas) y conserva los anteriores si falla.
- [ ] **Step 4: Correrlas.** Expected: PASS, y también `tests/hypr-rofi-colores.test.sh` y `lua tests/hypr-atajos.test.lua`.
- [ ] **Step 5: Verificar en el escritorio** con la bóveda falsa y clics reales (uinput): Bitwarden → clic en la carpeta → Proyectos → clic en la llave → Bitwarden. Comprobar también con un texto sin resultados. Los iconos de modos que aún no existen cierran el menú sin error.
- [ ] **Step 6: Commit** — `feat(hypr): el riel de rofi cambia de modo con un clic`

### Task 2: Modos apps, calculadora y emoji

**Files:**
- Create: `hypr/comun/rofi/{apps.py,calc.sh,emoji.sh,emoji.tsv}`, `hypr/comun/rofi/{apps,calc,emoji}.rasi`, `tests/hypr-modos.test.sh`

**Interfaces:**
- Consumes: `elegir` y `preparar_colores` de `comun.sh`.
- Produces: `apps.py --listar` (filas para rofi separadas por NUL: nombre, descripción e icono) y `apps.py` sin argumentos (elige y abre). `calc.sh --evaluar EXPR` imprime el resultado. `emoji.tsv`: `emoji<TAB>nombre<TAB>palabras clave` en español.

- [ ] **Step 1: Escribir las pruebas** con `XDG_DATA_HOME` y `XDG_DATA_DIRS` temporales:
  - `apps_escapa`: una app llamada `Tom & <Jerry>` sale como `<b>Tom &amp; &lt;Jerry&gt;</b>`.
  - `apps_oculta_nodisplay`: una con `NoDisplay=true` no aparece.
  - `apps_abre_la_elegida`: con índice 1 se ejecuta el `Exec` de la segunda app en orden alfabético.
  - `calc_evalua`: `--evaluar '2^10/4'` → `256`. Una expresión con `$(touch X)` no crea `X`.
  - `calc_copia`: después de un resultado, Enter lo manda a `wl-copy`; escribir otra expresión calcula de nuevo.
  - `emoji_es`: `emoji.tsv` tiene más de 1000 filas, todas con 3 columnas, y una con 😂 y la palabra `risa`.
- [ ] **Step 2: Correrlas.** Run: `bash tests/hypr-modos.test.sh` — Expected: FAIL.
- [ ] **Step 3: Implementar.**
  - `apps.py` usa `Gio.AppInfo.get_all()` y abre con `launch()`, sin heredar la terminal.
  - `calc.sh`: se escribe la expresión y Enter muestra el resultado como fila (`qalc -t -- EXPR`); Enter en la fila lo copia. Cada cálculo reabre el menú; no hay cálculo en vivo porque el plugin rofi-calc no permite el riel.
  - `emoji.tsv` se genera una vez de las anotaciones en español de Unicode CLDR y se versiona, con su aviso de licencia en `hypr/README.md`. Enter copia el emoji y lo escribe con `wtype`.
- [ ] **Step 4: Correrlas.** Expected: PASS.
- [ ] **Step 5: Verificar** con captura cada modo, y que el clic del riel recorra los tres.
- [ ] **Step 6: Commit** — `feat(hypr): modos de apps, calculadora y emoji en rofi`

### Task 3: Modos portapapeles, sesión y notificaciones

**Files:**
- Create: `hypr/comun/rofi/{portapapeles.sh,sesion.sh,notificaciones.sh}` y sus `.rasi`
- Modify: `hypr/README.md`, `tests/hypr-modos.test.sh`

**Interfaces:**
- Consumes: `elegir` de `comun.sh`.
- Produces: `sesion.sh` ejecuta: Bloquear `loginctl lock-session`, Salir `hyprctl dispatch 'hl.dsp.exit()'`, Suspender `systemctl suspend`, Reiniciar `systemctl reboot`, Apagar `systemctl poweroff`.

- [ ] **Step 1: Escribir las pruebas** con `cliphist`, `wl-copy`, `wtype`, `hyprctl`, `systemctl` y `makoctl` falsos:
  - `pega_en_app`: ventana activa `librewolf` → copia la entrada elegida y luego `wtype -M ctrl v`.
  - `pega_en_terminal`: ventana `kitty` → `wtype -M ctrl -M shift v`.
  - `borra_y_sigue`: Alt+D (código 10) pasa la línea exacta a `cliphist delete` y vuelve a abrir la lista.
  - `entrada_rara`: una entrada con `&`, `<b>` y comillas llega intacta a `cliphist decode`.
  - `sesion_apagar_confirma`: elegir Apagar abre una segunda lista «Cancelar / Apagar»; con Cancelar no se llama a `systemctl`. Igual con Reiniciar y Salir. Bloquear y Suspender no preguntan.
  - `notificaciones_historial`: con un JSON de `makoctl history -j`, una fila por notificación (resumen y texto escapados).
- [ ] **Step 2: Correrlas.** Expected: FAIL.
- [ ] **Step 3: Implementar.** Si no hay `makoctl` (caelestia), el modo de notificaciones avisa con `notify-send` y termina.
- [ ] **Step 4: Correrlas.** Expected: PASS.
- [ ] **Step 5: Verificar** el portapapeles real pegando un texto de prueba en una kitty y en un campo de librewolf. Restaurar al final lo que había copiado. Sesión: solo capturar, sin elegir.
- [ ] **Step 6: Documentar** los modos en `hypr/README.md` y hacer commit — `feat(hypr): modos de portapapeles, sesión y notificaciones`

> Al terminar esta tarea, todo el riel ya funciona en caelestia. Lo que sigue solo afecta al lab.

### Task 3b: Escritorio aparte para agentes (pedido por el usuario)

Un agente de IA (Claude, Codex, opencode…) abre un Hyprland oculto, lo usa y lo
ve sin quitarle al usuario el foco, el ratón ni el portapapeles.

**Files:**
- Create: `home/.local/bin/escritorio-agente`, `home/.agents/skills/escritorio-agente/SKILL.md`, `tests/escritorio-agente.test.sh`

**Interfaces:**
- Produces: `escritorio-agente abrir [--config F.lua] [--tamano 1280x800] [--env K=V]… | ejecutar CMD… | captura [ARCHIVO] [X,Y ANCHOxALTO] | ventanas | escribir TEXTO | tecla COMBO | clic X Y [izq|der|doble] | mover X Y | rueda N | mostrar | env | cerrar`. `ESCRITORIO_AGENTE=nombre` separa a varios agentes.
- Sustituye a `tests/hypr-lab-anidado.sh` en las Tareas 7 y 8.

- [ ] **Step 1: Pruebas** (se saltan fuera de Hyprland): clic en la segunda fila de un rofi la elige; `escribir` y `tecla` llegan; `captura` da un PNG del tamaño pedido; la ventana activa y el portapapeles del usuario no cambian; `cerrar` no deja procesos; sin abrir, cada orden falla con un mensaje claro.
- [ ] **Step 2: Implementar** solo con la biblioteca estándar de Python, `grim`, `wtype` y `hyprctl`; el clic usa `zwlr_virtual_pointer_v1` hablando directamente con el socket de Wayland.
- [ ] **Step 3: Instalar** el comando en `~/.local/bin` y el skill en `~/.agents/skills` y `~/.claude/skills`. Commit.

### Task 3c: Capturas con el teclado (pedido por el usuario)

**Files:**
- Create: `hypr/comun/rofi/{captura.sh,captura.rasi}`, `tests/hypr-captura.test.sh`
- Modify: `hypr/comun/atajos.lua`, `hypr/caelestia/{hypr-user.lua,hypr-vars.lua}`, `hypr/comun/rofi/menu.sh`

**Interfaces:**
- Produces: `captura.sh [area|ventana|pantalla|escritorio|repetir]`; sin argumento, menú con una tecla por opción (a, v, p, e, r). Copia el PNG, lo guarda en `Imágenes/Capturas de pantalla/` y avisa.
- Super+Shift+S: `area` directa; un clic sin arrastrar toma la ventana de debajo. Print: menú.

- [ ] **Step 1: Pruebas:** cada tecla del menú lanza su captura; cancelar no copia, no guarda y no avisa; `ventana` lista la activa primero y captura su geometría; `repetir` usa la última área y, si no hay, pide una; `escritorio` une todos los monitores.
- [ ] **Step 2: Implementar y verificar** en el escritorio de pruebas. En caelestia, `kbScreenshot = ""` libera Print. Commit.

### Task 4: Núcleo del lab

**Files:**
- Create: `hypr/shell/{lab.lua,nucleo.lua,especiales.lua}`, `tests/hypr-lab.test.lua`
- Modify: `hypr/comun/atajos.lua`, `tests/hypr-atajos.test.lua`

**Interfaces:**
- Consumes: `atajos.aplicar(acciones, bind)`, `menu.sh MODO`.
- Produces: `lab.lua` = `require("nucleo")("lab")`; `nucleo.lua` devuelve `function(perfil)`, con `perfil` = `"lab"` (la fase 4 añade `"lite"`).
- Produces: `especiales.alternar(nombre)`; `especiales.destino(actual, i, grupo) -> integer`.

**Atajos nuevos en `atajos.lua`** (mismas teclas que caelestia, salvo las marcadas):

| Teclas | Acciones |
| --- | --- |
| Ctrl+Super+L · Super+V · Super+Period · Ctrl+Alt+Delete | lanzador · portapapeles · emoji · sesion |
| Super+Q · F · Alt+F · Alt+Space · P | cerrar · pantalla_completa · maximizar · flotar · fijar |
| Super+Z / X, Super+clic izq. / der. | arrastrar · redimensionar |
| Super+Alt+flechas · Super+Minus · **Super+plus** | cambiar tamaño (en latam, `=` pide Shift) |
| **Ctrl+Super+C** | centrar (en latam, `\` no sale sola) |
| Alt+Tab · Shift+Alt+Tab · Super+Comma · Super+U | ventana siguiente / anterior · agrupar · desagrupar |
| Super+S · M · Ctrl+Shift+Escape | special · musica · sysmon |
| Super+Alt+S · Ctrl+Super+Shift+↑ / ↓ | mandar al special / traer del special |
| Super+Page_Up / Page_Down, Super+rueda, Ctrl+Super+←/→ | workspace anterior / siguiente |
| Super+W · C · E · Ctrl+Alt+V | librewolf · codium · thunar · pavucontrol |
| Print · Super+Shift+S · Super+Shift+C | captura (menú) · captura_area · color |
| Super+L · Super+Shift+L · Ctrl+Alt+C | bloquear · suspender · borrar notificaciones |
| Ctrl+Super+Space · **plus** · Minus · Backspace, teclas XF86 | multimedia, volumen (±10, máx. 100) y brillo |

Los números van en un bucle de `nucleo.lua`: Super+N ir; Super+Shift+N mandar sin
seguir; Super+Alt+N mandar; Ctrl+Super+N ir al grupo; Ctrl+Super+Alt+N mandar al grupo.

- [ ] **Step 1: Escribir las pruebas** con un `hl` simulado que registra las llamadas:
  - `destino`: `(1,3,false)→3`, `(14,3,false)→13`, `(10,10,false)→10`, `(14,3,true)→24`, `(1,1,true)→1`.
  - `todas_las_acciones`: cada acción de `atajos.teclas` tiene valor en el lab, y no hay teclas repetidas contando los números.
  - `teclas_sin_shift`: cada tecla de la tabla es el primer símbolo de alguna tecla física en `latam` y en `latam dvorak`, según `xkbcli compile-keymap`.
  - `launcher_coincide`: `kbLauncher` de `hypr-vars.lua` = `atajos.tecla("lanzador")`.
  - `alternar_lanza_una_vez`: sin ventana de la clase, ejecuta el comando; con ella abierta, no.
  - `whatsapp_aislado`: con un librewolf falso, recibe `--profile` del perfil propio, `--name whatsapp` y la URL; el `user.js` no borra cookies al cerrar.
  - `teclado`: global Dvorak, cuatro excepciones y `resolve_binds_by_sym`.
  - `sin_colores_arranca`: sin `~/.cache/hypr-shell/colores.lua`, o con él roto, `lab.lua` carga sin error.
- [ ] **Step 2: Correrlas.** Run: `lua tests/hypr-lab.test.lua && lua tests/hypr-atajos.test.lua` — Expected: FAIL.
- [ ] **Step 3: Implementar.**
  - Aspecto de partida: rounding 15, blur 8 con 2 pasadas, sombra 15 / potencia 4, layout dwindle, borde activo en primary. Animaciones: entrada de ventana y capas con curva de salida suave (0.05, 0.7, 0.1, 1); special con deslizamiento vertical y fundido.
  - Apps de cada special: `comunicacion` = Thunderbird y WhatsApp Web (`bin/whatsapp.sh`), nada más; `musica` = YouTube Music Desktop App; `sysmon` = btop en kitty; `todo` y `special` abren vacíos. Son una tabla al principio de `especiales.lua`.
  - `bin/whatsapp.sh` abre WhatsApp Web en un perfil de LibreWolf propio (`~/.local/share/whatsapp-web`, app_id `whatsapp`): los chats no quedan en el navegador normal, ni en su historial ni en su sesión. Un `user.js` conserva la sesión al cerrar, porque LibreWolf borra las cookies.
  - Privacidad (decisión del usuario: nadie debe leer ni escribir si se aleja): el README explica cómo activar el bloqueo propio de WhatsApp Web (Privacidad → Bloqueo de la aplicación, 1 minuto). La pantalla se bloquea con Super+L o sola (Tarea 8).
  - Volumen con `wpctl`, brillo con `brightnessctl`, multimedia con `playerctl`, color con `hyprpicker -a`, notificaciones con `makoctl dismiss --all`.
  - Reglas: flotantes y centrados los diálogos, pavucontrol y nm-connection-editor; imagen en imagen fija en una esquina.
  - `HYPR_ESQUEMA` se define con `hl.env` a `~/.cache/hypr-shell/esquema.json`.
- [ ] **Step 4: Correrlas** y validar: `Hyprland --verify-config -c "$PWD/hypr/shell/lab.lua"` — Expected: PASS y `config ok`.
- [ ] **Step 5: Commit** — `feat(hypr): núcleo del perfil lab`

### Task 5: Paquetes (los instala el usuario)

- [ ] **Step 1: Pedir al usuario** que corra:

```sh
sudo pacman -S --needed waybar mako matugen swaybg hyprlock hypridle thunderbird thunderbird-i18n-es-es
```

- [ ] **Step 2: Comprobar.** Run: `pacman -Q waybar mako matugen swaybg hyprlock hypridle` — Expected: seis versiones (y Thunderbird, que hoy no está instalado). Instalar mako no cambia caelestia: solo se activa si nadie atiende las notificaciones.

### Task 6: Colores, fondo y arranque

**Files:**
- Create: `hypr/shell/matugen/*`, `hypr/shell/bin/{fondo.sh,arranque.sh}`, `tests/hypr-fondo.test.sh`
- Modify: `hypr/comun/wallpaper.fish`, `hypr/shell/nucleo.lua`

**Interfaces:**
- Produces: `wallpaper.fish DIR SEGUNDOS [COMANDO…]` (por defecto, `caelestia wallpaper -r`); añade la carpeta `diurno` o `nocturno` al final del comando.
- Produces: `fondo.sh RUTA` (imagen, o carpeta para elegir una al azar): cambia el fondo y genera `~/.cache/hypr-shell/{esquema.json,colores.lua,waybar.css,mako.conf,hyprlock.conf}`.
- Produces: `esquema.json` con el mismo formato que el `scheme.json` de caelestia, para que `colores.sh` sirva sin cambios.

- [ ] **Step 1: Escribir las pruebas:**
  - `ciclo_termina_con_su_sesion`: sin el socket `$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock`, `wallpaper.fish` termina en vez de seguir.
  - `caelestia_por_defecto`: sin tercer argumento, llama a `caelestia wallpaper -r DIR/diurno` a las 12 h.
  - `esquema_valido`: con un PNG de prueba y el matugen real, `colores.sh` acepta el `esquema.json` generado.
  - `imagen_rota`: `fondo.sh` con un archivo que no es imagen sale con error y no toca los colores anteriores.
  - `sin_programas`: `arranque.sh` con `PATH` mínimo termina con 0 y deja un aviso por cada programa que falta.
- [ ] **Step 2: Correrlas.** Run: `bash tests/hypr-fondo.test.sh` — Expected: FAIL.
- [ ] **Step 3: Implementar.**
  - matugen: `scheme-tonal-spot`, modo dark, `--source-color-index 0` para que no pregunte. Las plantillas son los archivos completos de cada programa, no solo variables.
  - Después de generar: `waybar` con SIGUSR2, `makoctl reload` y `hyprctl reload`.
  - `arranque.sh`: colores iniciales si no hay caché; gnome-keyring, polkit (`hyprpolkitagent`), cliphist (texto e imagen), gammastep, mpris-proxy, hypridle, mako, waybar y el ciclo de fondo cada 3 h. Con `HYPR_SIN_SERVICIOS=1` solo arranca mako, waybar y el fondo.
- [ ] **Step 4: Correrlas.** Expected: PASS.
- [ ] **Step 5: Comprobar** que el wallpaper de caelestia sigue cambiando con el script modificado, y hacer commit — `feat(hypr): colores con matugen, fondo y arranque del lab`

### Task 7: Barra con Pac-Man

**Files:**
- Create: `hypr/shell/waybar/config.jsonc`, `hypr/shell/bin/{agentes.sh,boveda.sh}`, `tests/hypr-barra.test.sh`
- Modify: `hypr/shell/matugen/waybar.css`

**Interfaces:**
- Consumes: `~/.cache/hypr-shell/waybar.css`, `menu.sh apps`, `tmux-agent next`.
- Produces: `agentes.sh` y `boveda.sh`, que imprimen una línea JSON `{text, tooltip, class}`; `agentes.sh` no imprime texto si nadie espera.
- Consumes: `escritorio-agente abrir --config hypr/shell/lab.lua --env HYPR_SIN_SERVICIOS=1` para verlo. Usar el lab anidado a diario sigue fuera de alcance.

- [ ] **Step 1: Escribir las pruebas** con un tmux aislado y un `rbw` falso:
  - `nadie_espera`: panes `working` y `done` → `text` vacío.
  - `espera_uno`: un pane `blocked` con nombre `Claude` → `󰚩 Claude espera`. Con dos: `󰚩 2 esperan`.
  - `sin_tmux`: sin servidor, `text` vacío y código 0.
  - `boveda`: abierta y cerrada dan clase `abierta` y `cerrada`.
  - `config_valida`: `config.jsonc` se lee, sus scripts existen y son ejecutables, y el título de la ventana lleva `escape: true`.
- [ ] **Step 2: Correrlas.** Run: `bash tests/hypr-barra.test.sh` — Expected: FAIL.
- [ ] **Step 3: Implementar** según `barra-geek-v6.html`:
  - Izquierda: logo de la distro (clic abre el lanzador), workspaces 1–5 persistentes, título de la ventana escapado y con máximo 40 caracteres.
  - Centro: `HH:MM` y `mar 22 dic`.
  - Derecha: agentes (clic: `tmux-agent next` y enfoca kitty), candado (clic: `rbw lock`), RAM, volumen (clic: silenciar; rueda: ±5), red (clic: nm-connection-editor), batería (oculta si no hay).
  - Pac-Man:

| Estado | Glifo | Color |
| --- | --- | --- |
| activo | U+F0BAF | primary |
| visible en el otro monitor | U+F0BAF | outline |
| con ventanas | U+F02A0 | tertiary / secondary / error, por posición |
| vacío | bolita pequeña | outline |
| urgente | U+F02A0 | azul `#7f9cff`, parpadea |
| special abierto | power pellet | tertiary, pulso de 1,6 s |

- [ ] **Step 4: Correrlas.** Expected: PASS.
- [ ] **Step 5: Verificar con capturas del lab anidado** los seis estados, comparados con el boceto, y un clic en un workspace. Medir el RSS de waybar, mako y swaybg y anotarlo en el README como referencia para la lite.
- [ ] **Step 6: Commit** — `feat(hypr): barra del lab con workspaces Pac-Man`

### Task 8: Notificaciones y bloqueo

**Files:**
- Create: `hypr/shell/hypridle.conf`, `tests/hypr-bloqueo.test.sh`
- Modify: `hypr/shell/matugen/{mako.conf,hyprlock.conf}`

- [ ] **Step 1: Escribir las pruebas:** las plantillas de mako y hyprlock no dejan ningún `{{…}}` sin resolver, y `hypridle.conf` bloquea antes de suspender.
- [ ] **Step 2: Correrlas.** Run: `bash tests/hypr-bloqueo.test.sh` — Expected: FAIL.
- [ ] **Step 3: Implementar.**
  - mako: arriba al centro, 360 px, radio 26, `surfaceContainer`; críticas en `errorContainer` y sin caducar; historial de 50.
  - hyprlock: fondo actual desenfocado, reloj grande en Rubik, campo de contraseña con forma de píldora en primary. El mensaje de error y el aviso de Bloq Mayús deben ser visibles.
  - hypridle: bloquea a los 5 min y antes de suspender, apaga la pantalla a los 5,5 min. No suspende solo.
- [ ] **Step 4: Correrlas.** Expected: PASS.
- [ ] **Step 5: Verificar en el lab anidado** una notificación normal y una crítica, con capturas. hyprlock **no** se prueba en la sesión real sin avisar: se prueba en el anidado y luego en la Tarea 9.
- [ ] **Step 6: Commit** — `feat(hypr): notificaciones y bloqueo del lab`

### Task 9: Sesión de SDDM y prueba completa

**Files:**
- Create: `hypr/sesiones/hyprland-lab.desktop`
- Modify: `hypr/README.md`, `PRODUCT.md` (si algo ya no coincide)

- [ ] **Step 1: Crear el `.desktop`** con `Name=Hyprland (lab)` y `Exec=start-hyprland -- --config @REPO@/hypr/shell/lab.lua`. Validar el resultado con `desktop-file-validate`.
- [ ] **Step 2: Documentar en el README** la instalación, los atajos del lab, cómo cambiar las apps de cada special y cómo quitarlo (`sudo rm` del `.desktop`).
- [ ] **Step 3: Correr todas las pruebas** (`tests/hypr-*`, `tests/tmux-agent.test.sh`, `tests/codex-fish.test.fish`). Expected: 0 fallos.
- [ ] **Step 4: Commit** — `feat(hypr): sesión del lab para SDDM`
- [ ] **Step 5: Pedir al usuario** que instale la sesión desde la raíz del repo:

```sh
sed "s|@REPO@|$PWD|" hypr/sesiones/hyprland-lab.desktop | sudo install -Dm644 /dev/stdin /usr/local/share/wayland-sessions/hyprland-lab.desktop
```

- [ ] **Step 6: Lista para el usuario**, que tiene que cerrar sesión para probarla:
  1. Entrar a «Hyprland (lab)»; `hyprctl configerrors` vacío.
  2. Escribir y moverse con el teclado integrado y con el Corne.
  3. Super+B, Super+V y Ctrl+Super+L, con clics en el riel, en los dos monitores.
  4. Super+L y desbloquear; suspender y volver.
  5. Salir y entrar a caelestia: mismo wallpaper, mismos colores en Super+B, y `pgrep -a 'waybar|mako|swaybg|hypridle'` sin resultados.
