# Hyprland en tres perfiles: caelestia, lab y lite

Fecha: 2026-12-22. Tamaño: proyecto. Estado: aprobado por el usuario (2026-12-22).

Perfil del producto para diseño: `PRODUCT.md` (raíz del repo).
Bocetos de referencia (no versionados): `.superpowers/brainstorm/38467-1797816727/content/`
— `barra-geek-v6.html`, `isla-notif-v7.html`, `rofi-refinado-v9.html`.

## Intención

Tener el mismo escritorio de trabajo, con la misma memoria muscular, en tres
máquinas, sin perder el caelestia que hoy funciona bien:

- **Caelestia** (CachyOS de la laptop y escritorio): se queda como está, con
  personalizaciones que no tocan su código.
- **Lab** (CachyOS y escritorio, otra sesión en SDDM): espacio libre para
  explorar un escritorio propio, aislado de caelestia.
- **Lite** (Fedora de la laptop y PC del trabajo): el mismo código del lab en modo
  ligero. Reemplaza a ML4W en el trabajo, cuyo aspecto no le gusta al usuario.

Lo que más ayuda en el día a día: pegar contraseñas de Bitwarden fuera del
navegador, pegar en WhatsApp desde el historial y tener los atajos de caelestia
(Super+D, Super+M, …) en todas partes.

## Metas

- Mismos atajos en los tres perfiles, definidos en un solo lugar.
- Super+B abre un selector de Bitwarden que escribe usuario, contraseña o TOTP en
  cualquier app.
- Lab y lite comparten código; lo que se prueba en el lab pasa a la lite cambiando
  ajustes, no copiando archivos.
- Lite: menos de **100 MB** de RAM en reposo para barra, isla, notificaciones y
  fondo juntos (sin contar Hyprland). Caelestia ocupa hoy unos 340 MB. **El límite
  manda:** si la isla lo rompe, la lite usa la alternativa con mako (ver
  "Isla de notificaciones").
- Caelestia recibe solo cambios por sus archivos oficiales de usuario.
- La parte visual del lab y la lite se siente de la familia de caelestia
  (Material You, formas redondeadas), con toques geek.

## No metas

- Modificar el QML de caelestia (opción "2"). Queda para una fase posterior,
  dentro del lab, y requiere aislar su configuración de la del caelestia estable.
- Filtros de Thunderbird.
- Paneles tipo dashboard/sidebar en el lab o la lite.
- Indicador de la capa de input-remapper en la barra.

## Anti-metas

- Que una actualización de caelestia rompa el perfil caelestia, o que el lab
  toque `~/.config/hypr` (es un symlink al repo de caelestia).
- Que la lite se vea como ML4W o como una barra genérica.
- Que pegar una contraseña pase por el historial del portapapeles.
- Mantener un cuarto proyecto: el lab y la lite no se bifurcan.

## Restricciones verificadas

- Hyprland 0.57.2 se configura en Lua (`hyprland.lua`); 0.57 ya no lee `.conf`.
  Hyprland ≥ 0.55 requiere Lua 5.5, y Fedora trae 5.4: hay que usar un COPR.
  Se usa `lionheartp/Hyprland`, que publica 0.57 para Fedora 44 y 45 (comprobado el
  2026-12-23) y también trae Quickshell.
- `start-hyprland -- --config <ruta>/hyprland.lua` carga otra configuración
  (wiki de Hyprland, "Configuring > Core"). Esto permite el lab como sesión
  separada, y abrirlo anidado dentro de una ventana de la sesión de caelestia.
- SDDM es el gestor de sesiones en CachyOS; hoy hay `hyprland.desktop`,
  `hyprland-uwsm.desktop`, Plasma y COSMIC en `/usr/share/wayland-sessions/`.
- `~/.config/hypr` → `~/.local/share/caelestia/hypr` (repo de caelestia, con
  cambios locales). Personalización oficial: `~/.config/caelestia/hypr-user.lua`,
  `hypr-vars.lua`, `shell.json` y `cli.json`.
- `caelestia/overwrites/*.conf` del repo están en el formato viejo y ya no
  aplican; la configuración vigente está en `~/.config/caelestia/*.lua`.
- Caelestia guarda su paleta en `~/.local/state/caelestia/scheme.json`
  (`variant: tonalspot`, mapa `colours`). matugen usa por defecto el mismo
  algoritmo (tonal spot), así que el mismo wallpaper produce la misma paleta.
- `shell.json` de caelestia acepta, entre otras: `launcher.actions`
  (`name, icon, description, command, enabled, dangerous`),
  `launcher.vimKeybinds`, `launcher.favouriteApps`, `bar.workspaces`
  (`label, occupiedLabel, activeLabel, workspaceIcons…`), `general.apps`,
  `general.idle`, `general.battery`, `notifs.*`, `utilities.toasts.*`
  (leído de los tipos de `Caelestia.Config` instalados).
- Los special workspaces de caelestia (`fn.toggle`) leen las apps de
  `~/.config/caelestia/cli.json` → `toggles`. Por defecto: comunicación =
  Discord + WhatsApp, música = Spotify (spicetify) / Feishin, sysmon = btop en
  foot, todo = Todoist. Caelestia es GPL-3.0.
- Teclado actual: `kb_layout = latam`, repetición 250/35. Terminal kitty,
  navegador librewolf, lanzador de caelestia en Ctrl+Super+L. **Destino: Dvorak**
  (ver "Teclado Dvorak"). Hay teclados con Dvorak en su firmware: ahí el sistema
  usa `latam` sin variante. Con los demás teclados se usa `latam` + `dvorak` en
  Hyprland (confirmado por el usuario).
- Bitwarden: Vaultwarden propio, sin segundo factor para la bóveda. `rbw`
  funciona con un servidor propio (`base_url`). La URL va en la configuración
  local de rbw y no se versiona.
- Las fuentes Rubik, Material Symbols Rounded y CaskaydiaCove Nerd Font (incluye
  Pac-Man `U+F0BAF`, fantasma `U+F02A0`, robot `U+F06A9`) están instaladas en
  CachyOS. En Fedora hay que instalarlas.
- Convención del repo: los archivos versionados son la fuente; documentar en el
  README de cada carpeta cómo se instalan.

## Enfoques considerados

- **1. Caelestia tal cual + lo compartido.** Poco trabajo; pero lo vistoso
  (islas, Pac-Man, isla de notificaciones) no cabe en caelestia sin modificarla.
- **2. Modificar caelestia por dentro (QML).** Lo más pulido, pero con conflictos
  en cada actualización de caelestia.
- **3. Reemplazar caelestia por waybar + eww + rofi.** Una sola base, más ligera;
  se pierden el dashboard y los paneles de caelestia.
- **Elegido: tres perfiles.** Caelestia como en (1), sin tocar su código. El lab,
  en una sesión aparte, explora (3), y más adelante (2). La lite es el lab en modo
  ligero. El usuario lo propuso así para no arriesgar el caelestia que funciona y
  tener libertad para experimentar.

Dentro del lab y la lite se eligió un **híbrido waybar + Quickshell** (el diseño
original decía eww). waybar dibuja las
islas laterales con módulos ya hechos, y Pac-Man sale de sus iconos por estado,
sin scripts. Quickshell dibuja solo la isla central, porque el morph de las
notificaciones necesita que reloj y notificación sean el mismo widget. La
alternativa "todo en un solo programa" se descartó por la cantidad de scripts propios que
requiere; queda abierta si más adelante se quiere animar a Pac-Man.

## Diseño

### Estructura en el repo

Carpeta nueva `hypr/` en la raíz del repo (nombres orientativos; el builder puede
ajustarlos):

```
hypr/
├── comun/                 # lo usan los tres perfiles
│   ├── atajos.lua         # tecla → nombre de acción (tabla única)
│   ├── reglas.lua         # reglas de ventana y special workspaces (lab/lite)
│   ├── rofi/              # tema "riel de modos", modos y scripts (Bitwarden, proyectos…)
│   └── wallpaper.fish     # rotación día/noche (hoy en ~/.config/caelestia/)
├── shell/                 # lab + lite
│   ├── nucleo.lua         # carga comun/, aplica el perfil (lab|lite)
│   ├── lab.lua            # entrada del lab: perfil = "lab"
│   ├── lite.lua           # entrada de la lite: perfil = "lite"
│   ├── waybar/            # islas laterales
│   ├── quickshell/        # isla central (reloj + notificaciones)
│   ├── mako/              # notificaciones (sin ventana propia, ver abajo)
│   ├── hyprlock/ hypridle/
│   └── matugen/           # plantillas de colores para waybar, quickshell, mako, rofi, hyprlock
├── caelestia/             # perfil caelestia (sustituye a caelestia/overwrites/)
│   ├── hypr-user.lua      # carga comun/atajos.lua con acciones de caelestia
│   ├── hypr-vars.lua
│   ├── shell.json
│   └── cli.json           # si se cambia algo de los toggles
└── sesiones/
    └── hyprland-lab.desktop
```

La carpeta `caelestia/overwrites/` del repo queda obsoleta. Se retira o se marca
como histórica cuando `hypr/caelestia/` la reemplace.

**Instalación (decisión mía):** symlinks desde `~/.config/...` a `hypr/`,
creados por un script corto por perfil que antes respalda lo que reemplaza. En la
lite, `~/.config/hypr/hyprland.lua` es un archivo de una línea que carga
`hypr/shell/lite.lua` (en Fedora no hay caelestia ocupando `~/.config/hypr`). En
el lab, la sesión SDDM ejecuta
`start-hyprland -- --config <repo>/hypr/shell/lab.lua`. Instalar el `.desktop` en
`/usr/local/share/wayland-sessions/` requiere sudo: se entrega como comando para
que el usuario lo corra.

### Atajos compartidos

`comun/atajos.lua` define cada atajo una sola vez como **tecla → nombre de
acción** (por ejemplo `"SUPER + B" → "bitwarden"`). Cada perfil entrega una tabla
**acción → comando**:

- Caelestia: `launcher` → `caelestia:launcher`, `portapapeles` →
  `caelestia clipboard`, etc. Solo se registran atajos que caelestia no define,
  o los que el usuario ya cambió (Super+H para el lanzador). Así no hay
  duplicados con `keybinds.lua` de caelestia.
- Lab/lite: las mismas acciones apuntan a rofi, hyprlock, grim/slurp, etc.

Teclas: las mismas de `~/.config/hypr/variables.lua` de caelestia, con los
cambios del usuario (`kbLauncher = SUPER + H`). Atajo nuevo en los tres
perfiles: **Super+B → Bitwarden**. Lab y lite reproducen además: workspaces 1–10
y grupos, mover/redimensionar, special workspaces (Super+S, Super+D
comunicación, Super+M música, Super+R todo, Ctrl+Shift+Esc btop), Super+V
portapapeles, Super+Punto emoji, capturas (Print, Super+Shift+S región), color
picker, bloqueo (Super+L), sesión (Ctrl+Alt+Supr), multimedia, volumen y brillo.

Special workspaces en lab/lite: una función propia y corta que enfoca o crea el
special, lanza la app si no está abierta y lo oculta si ya estaba activo, con una
tabla de apps por workspace. Debe escribirse de cero (no copiar `functions.lua`
de caelestia, que es GPL-3.0). Si se copia, hay que conservar su aviso de licencia.

### Lab y lite: perfiles de un mismo código

| Aspecto | Lab | Lite |
|---|---|---|
| Blur, sombras | sí (los valores de caelestia como referencia) | no |
| Animaciones de Hyprland | completas | cortas o mínimas |
| Islas, Pac-Man, extras, isla de notificaciones, rofi | sí | sí |
| Experimentos nuevos | permitidos, detrás de un ajuste | solo cuando se aprueban en el lab |

El perfil se elige en el archivo de entrada (`lab.lua` / `lite.lua`). No se
detecta por hostname ni por distro.

### Barra (lab y lite)

Tres islas flotantes arriba, separadas, sobre el wallpaper, con radio completo,
fondo `surfaceContainer` al ~92 % y sombra neutra.

- **Izquierda (waybar):** logo de la distro (Fedora en la lite; en el lab, el de
  CachyOS/Arch). Al hacer clic abre el lanzador. Después, los workspaces Pac-Man y
  el título de la ventana activa.
- **Centro (Quickshell):** reloj HH:MM y fecha corta. Es la isla de notificaciones (ver
  abajo).
- **Derecha (waybar):** aviso de agentes, candado de Bitwarden, RAM usada,
  volumen, red y batería.

**Workspaces Pac-Man** (con `format-icons` por estado y workspaces persistentes):

| Estado | Glifo | Color |
|---|---|---|
| Activo | Pac-Man `U+F0BAF` | primary |
| Con ventanas | fantasma `U+F02A0` | rotación tertiary / secondary / error |
| Vacío | bolita pequeña | outline |
| Urgente | fantasma "asustado" | azul + parpadeo |
| Special abierto | power pellet | tertiary, pulso suave (sin brillo de color) |

**Extras de la barra:**
- **Agentes:** aparece solo cuando un agente de tmux (Claude, Codex, pi) espera
  respuesta. Muestra robot `U+F06A9` + "Claude espera" en una pastilla tertiary.
  Toma el estado del sistema de agentes de tmux que ya existe en el repo
  (`docs/superpowers/specs/2026-11-28-tmux-agentes-codex-panel-design.md`).
- **Candado de Bitwarden:** abierto o cerrado según `rbw unlocked`; con un clic
  se bloquea.
- **RAM:** la memoria usada, para vigilar el límite; Ctrl+Shift+Esc abre btop.

Iconos: todos de CaskaydiaCove Nerd Font Propo (incluye Material Design Icons),
para no mezclar familias. Texto en Rubik.

### Isla de notificaciones (lab y lite)

Estilo Dynamic Island. Cuando llega una notificación, la isla del reloj se estira
(≈150×30 → ≈360×58 px, radio de píldora a ~26 px). Hace un fundido de reloj a
notificación (icono en una cajita tonal, título y una línea de texto), espera y
se encoge de vuelta. Para notificaciones críticas, el fondo pasa a
`errorContainer`. Con varias seguidas, se encolan.

- **mako** sigue siendo el servidor de notificaciones, pero no muestra ventana
  propia cuando hay isla. Hoy la isla es a la vez el servidor de notificaciones, y
  mako solo se usa donde no la hay.
- Clic en la isla: abre la acción por defecto de la notificación, si la hay.
- Con `prefers-reduced-motion` o en modo no molestar, la notificación aparece sin
  animación de tamaño.
- Presupuesto en la lite: waybar + isla + mako + fondo < 100 MB (estimado 60–70).
  Es criterio de aceptación. Por eso hay que construir desde el principio un ajuste
  `notificaciones = "isla" | "tarjeta"`. "tarjeta" usa mako con ventana propia,
  arriba al centro, con la forma de la isla y la animación de capas de Hyprland
  (aparece encima del reloj, sin Quickshell). Si la medición de la lite pasa de 100 MB, la
  lite usa "tarjeta" y no arranca la isla. El lab siempre usa "isla".
- **Críticas:** la isla se queda abierta hasta que se descartan (clic o atajo).
- **Historial:** modo "notificaciones" en rofi, con Super+Shift+N (ver la tabla
  Dvorak), con las notificaciones recientes de `makoctl history`. Ctrl+Alt+C las
  borra todas.
- **No molestar:** un atajo lo activa y desactiva (modo de mako). Mientras está
  activo, la isla muestra un icono y las notificaciones van directo al historial.

**Actualización (2026-12-23):** la isla se hizo con Quickshell en vez de eww, y el
historial se abre con el ratón, sin atajo. Se elige por equipo con
`shell/bin/isla.sh si|no`: por defecto, sí en el lab y no en la lite. Medido en
CachyOS con un monitor (barra, notificaciones y fondo): 33 MB de Pss y 109 MB de RSS
con mako; 143 MB y 290 MB con la isla. RSS cuenta varias veces las bibliotecas
compartidas, así que el límite de 100 MB de la lite se mide en Pss.

### Modos de energía (lab y lite)

Hechos los dos (`shell/bin/modo.sh`). Falta probar Mochila con la tapa cerrada en la laptop.

Dos modos que se encienden a mano y se apagan solos al cerrar la sesión. Mientras uno
está activo, la barra muestra su icono, y un clic lo apaga. Se encienden desde el menú
de sesión (Ctrl+Alt+Supr). Uno excluye al otro.

| | Despierto | Mochila |
|---|---|---|
| Para | leer, presentar, ver algo largo | la laptop cerrada en la mochila; la PC del trabajo encendida sin nadie delante |
| Pantalla | no se apaga ni se bloquea sola | se bloquea y se apaga al activarlo |
| Suspensión | no | no, tampoco al cerrar la tapa |
| Aviso al teléfono | como siempre | siempre, aunque el pane del agente esté enfocado |

**Mecanismo:** `systemd-inhibit` mantiene el bloqueo mientras vive el modo; hypridle
ya respeta el de `idle`. Despierto usa `idle:sleep` y Mochila
`sleep:handle-lid-switch`. En CachyOS, polkit permite los tres sin contraseña a la
sesión activa; falta verificarlo en Fedora. logind ignora por defecto los bloqueos
de `sleep` al cerrar la tapa, por eso hace falta `handle-lid-switch`.

**Mochila:**
- **Al activarlo comprueba** que Tailscale esté conectado, que `sshd` acepte
  conexiones, que exista la configuración de ntfy y cuánta batería queda. Dice qué
  falta y manda un aviso de prueba al teléfono. Si falta algo, pregunta antes de seguir.
- **Avisos:** reutiliza el push de `tmux-agent` (`~/.config/tmux-agent/ntfy.curl`).
  Hoy `is_viewing` da por visto el pane enfocado, aunque la tapa esté cerrada: en este
  modo debe avisar siempre. El push no lleva nombres de proyecto ni contenido.
- **Red:** el hotspot del teléfono se conecta solo y sin ahorro de energía del wifi. Se
  configura una vez en NetworkManager (README), no en cada activación.
- **Batería:** avisa al teléfono al 20 %; al 10 % avisa, termina el modo y suspende.
- **Calor:** una laptop cerrada en una mochila ventila mal. El modo usa el perfil de
  ahorro de energía. Si la temperatura se mantiene alta, avisa y suspende; el umbral
  se decide midiendo en la laptop.
- **Termina** al desbloquear en el equipo, para que no se quede encendido por olvido.
  Conectarse por SSH no lo termina.
- **Sin batería (PC del trabajo):** igual, sin las reglas de batería y tapa.

**Verificación:** con la tapa cerrada 10 minutos y los datos del teléfono, SSH por
Tailscale responde y llega el aviso de un agente que termina, también si su pane
estaba enfocado. Al desbloquear, cerrar la tapa vuelve a suspender.

### Pantalla de bloqueo

Tres niveles. Ninguno muestra el contenido de las notificaciones.

| Elemento | Caelestia (hoy) | Lab | Lite |
|---|---|---|---|
| Hora, fecha, foto, distribución, Bloq Mayús | sí | sí (hecho) | sí (hecho) |
| Letras como polígonos animados | sí | sí (hecho) | si hay Quickshell: solo gasta memoria con la pantalla bloqueada |
| Batería | sí | sí (hecho) | sí (hecho) |
| Agentes: cuántos esperan o terminaron | no | sí (hecho) | sí (hecho) |
| Modo Despierto o Mochila activo | no | sí (hecho) | sí (hecho) |
| Canción y controles | sí | sí (hecho) | no |
| Número de notificaciones | con contenido | sí, solo el número (hecho) | no |
| Clima, recursos, ficha del sistema | sí | no | no |

### rofi: lanzador, Bitwarden y portapapeles (lab y lite; Bitwarden también en caelestia)

Ventana centrada en pantalla con **riel de modos** a la izquierda: una franja
oscura con un icono por modo. Arriba, apps, proyectos, calculadora y emoji;
abajo, Bitwarden y portapapeles. El modo activo va en primary. Del lado derecho:
título del modo + contador ("3 de 214"), buscador con prompt Pac-Man y filas de
dos líneas (nombre + descripción) con icono en una cajita tonal. La selección va
en `primaryContainer`. Radio ~28 px, sombra neutra y contorno sutil.

- **Lanzador** (Super+H): apps. El modo **proyectos** lista los repos y abre
  kitty en la sesión de tmux de ese repo.
- **Bitwarden** (Super+B): `rbw` + `rofi-rbw`, contra el Vaultwarden propio. El acento cambia a **tertiary
  (rosa)** para dejar claro que se va a escribir un secreto, y se muestra cuánto
  falta para que la bóveda se bloquee. Enter o
  clic copia la contraseña (con borrado automático); Alt+Enter escribe usuario +
  Tab + contraseña con `wtype`; Alt+1 escribe el usuario, Alt+2 la contraseña y
  Alt+3 el TOTP. Los secretos no deben quedar en
  cliphist.
- **Portapapeles** (Super+V): historial de cliphist. Enter pega y Alt+D borra.

Se usa rofi (Wayland nativo desde 2.0) y no fuzzel, porque fuzzel no permite los
atajos internos que necesita rofi-rbw y así hay un solo tema. rofi solo corre
mientras está abierto, así que no cuenta para el límite de RAM.

### Colores

- Lab/lite: **matugen** genera Material You (tonal spot, modo oscuro) desde el
  wallpaper actual y escribe las plantillas de waybar, Quickshell, mako, rofi y hyprlock.
  Se regenera al cambiar el fondo (el script día/noche lo dispara).
- Caelestia: el tema de rofi lee `~/.local/state/caelestia/scheme.json`, por
  plantilla de caelestia o con un script que la convierte. **El método lo elige
  el builder**, con la condición de que Bitwarden en caelestia use los colores
  vigentes.

### Perfil caelestia: cambios no invasivos

Todo pasa por los archivos de usuario de caelestia y se versiona en
`hypr/caelestia/`:

1. **Migrar al repo** la configuración vigente: `hypr-user.lua` (latam +
   wallpaper), `hypr-vars.lua` (kitty, librewolf, Super+H) y `shell.json`.
   Se reemplaza `caelestia/overwrites/` y se actualiza `caelestia/README.md`.
2. **Super+B → Bitwarden** con el rofi compartido.
3. **Acciones en el lanzador de caelestia** (`launcher.actions`): "Bitwarden"
   (abre rofi-rbw), "Proyectos" (selector de repos → tmux) y "Bloquear bóveda"
   (`rbw lock`).
4. `general.apps.terminal = kitty`, para que coincida con `hypr-vars.lua`.
5. Teclas de caelestia movidas por Dvorak (ver "Teclado Dvorak"), con
   `hypr-vars.lua`. `launcher.vimKeybinds` **no** se activa: usa hjkl de QWERTY.
6. **Disponible, pero apagado:** Pac-Man en los workspaces de caelestia con
   `bar.workspaces.label / occupiedLabel / activeLabel`. El usuario dijo que
   caelestia le gusta sin Pac-Man, así que se documenta cómo activarlo y no se
   activa.

Riesgo a revisar: si caelestia reescribe `shell.json` desde su interfaz, un
symlink podría reemplazarse por un archivo. **El builder lo comprueba** y, si pasa,
usa una copia con instrucciones de sincronización en lugar de symlink.

### Lo que caelestia daba y el lab/lite reponen

- Bloqueo: hyprlock (Super+L), con hypridle para bloquear antes de suspender.
- Sesión: modo de rofi con bloquear, salir, suspender, reiniciar y apagar.
- Capturas: grim + slurp → portapapeles (Print pantalla; Super+Shift+S región).
  Grabación con gpu-screen-recorder, en el mismo menú (hecha).
- Color picker: hyprpicker.
- Wallpaper: mismo script día/noche, con swaybg u otro fondo ligero.
- Arranque: gnome-keyring, polkit, cliphist, gammastep y mpris-proxy, como en
  `execs.lua` de caelestia.

### Teclado Dvorak (los tres perfiles)

El usuario va a escribir en Dvorak. Se mueve con **d / r / t / n**, que es como
usa nvim en Dvorak. El criterio que pidió es mixto: lo más usado se adapta a
Dvorak y lo que choca se resuelve sin perder sus atajos favoritos. La tabla de
abajo es **propuesta mía** sobre ese criterio y viene de su Hyprland anterior
(`hyprland/hyprland.conf`: Super+d/n/t/r para el foco, Ctrl+Super para mover
ventanas, Super+Return para kitty).

- Layout **por teclado** (confirmado por el usuario):
  - Teclados con Dvorak en su firmware (el del escritorio y el Vial del trabajo):
    `latam` sin variante. El firmware ya hace el Dvorak.
  - Teclados sin Dvorak en firmware (el integrado de la laptop y cualquier otro):
    `latam` + `dvorak` en Hyprland.
  - En Hyprland: valor global `latam dvorak` y una regla por dispositivo
    (`latam` sin variante) para los teclados con Dvorak en firmware. Los nombres
    de los dispositivos salen de `hyprctl devices` en cada máquina.
- Teclas por keysym (como Hyprland las trata por defecto): "Super+D" es la tecla
  que en Dvorak escribe d.

| Atajo | Acción | Cambio |
|---|---|---|
| Super + d / r / t / n | foco ← / ↓ / ↑ / → | nuevo (Dvorak) |
| Ctrl + Super + d / r / t / n | mover ventana ← / ↓ / ↑ / → | nuevo (Dvorak) |
| Super + flechas, Super+Shift + flechas | foco / mover | se quedan |
| Super + Shift + D | special "comunicación" (WhatsApp Web con perfil propio; en la lite, también Thunderbird) | antes Super+D |
| Super + Shift + R | special "todo" | antes Super+R |
| Super + Return | terminal (kitty) | antes Super+T |
| Super + Shift + N | historial de notificaciones (lab/lite) / sidebar (caelestia) | antes Super+N |
| Super + H | lanzador | antes Ctrl+Super+L |
| Super + G | chats de WhatsApp | nuevo |
| Super + W | navegador (en la lite, Firefox Developer Edition) | misma tecla |
| Super + M, Super + S, Super + B, Super + V, Super + L… | igual que caelestia | sin cambio |

En caelestia, los cambios se hacen con sus variables (`kbCommunicationWs`,
`kbTodoWs`, `kbTerminal`, `kbShowSidebar` en `hypr-vars.lua`). Super+d/r/t/n y
Ctrl+Super+d/r/t/n se agregan en `hypr-user.lua`. Antes de agregarlos, verificar
que caelestia no use esas combinaciones para otra cosa.

- rofi: además de las flechas, Ctrl+r baja y Ctrl+t sube en la lista.
- Al instalar cada máquina, anotar qué teclados tienen Dvorak en firmware y
  poner la regla de cada uno. Si falta una regla, ese teclado queda en "doble
  Dvorak".

### input-remapper (solo la laptop con Fedora)

Instalar input-remapper desde los repos de Fedora y cargar al inicio el preset de
la capa: `<>` + hjkl → flechas; AltGr + Tab / a / s / d / f → Esc / Enter /
tilde / ç / Backspace; `<>` + i / o → paréntesis. El preset elegido debe quedar
en `config.json` → `autoload` (hoy vacío). En el trabajo no se usa, porque ahí
está el teclado Vial.

Hoy los tres presets con la capa (`elchido`, `programing`, `superTeclas`) están
hechos para el teclado USB externo "BY Tech Usb Gaming Keyboard". El preset del
teclado integrado ("AT Translated Set 2 keyboard") está vacío.

- **Preset elegido por el usuario: el modificado más recientemente.** Según git es
  `superTeclas.json` (2024-12-19). Las fechas de los archivos no sirven porque
  todos tienen la del checkout.
- Decisión mía: aplicarlo al teclado USB tal cual y copiarlo al teclado
  integrado, que usa los mismos códigos evdev (la tecla `<>` es el código 86).
- input-remapper mapea teclas **físicas**, así que la capa no cambia con Dvorak.
  Pero las salidas como `Shift_L+8` (paréntesis) dependen del layout: hay que
  verificarlas con `latam dvorak` y ajustarlas si escriben otro carácter.

### PC del trabajo: salida de ML4W

**Actualización (2026-12-23):** la lite es una sesión aparte con su propio `--config`, así
que no hace falta quitar los symlinks de ML4W ni tocar `~/.config/hypr`.

ML4W controla `~/.config/hypr` con symlinks. El usuario puede agregar COPR con
sudo en esa máquina. Volver a ML4W solo requiere **documentación**: no hace falta
que ML4W siga usable como otra sesión. Hyprland 0.57 ya no lee `.conf`, así que
ML4W puede dejar de arrancar al actualizar.

Antes de instalar la lite: respaldar `~/.config/hypr` y los demás directorios que
toque, y quitar los symlinks de ML4W solo en lo que la lite reemplaza. En el
README, documentar cómo volver atrás: restaurar el respaldo y, si hace falta,
regresar a la versión anterior de Hyprland o al COPR anterior.

## Paquetes por perfil (a verificar en cada distro)

- Lab y lite: hyprland ≥ 0.57 (COPR en Fedora), waybar, quickshell (con la isla), mako, rofi ≥ 2.0,
  rbw, rofi-rbw, wtype, cliphist, wl-clipboard, matugen, hyprlock, hypridle,
  grim, slurp, hyprpicker, swaybg (o equivalente), pinentry gráfico para rbw,
  fuentes Rubik + CaskaydiaCove Nerd Font.
- Solo en la laptop con Fedora: input-remapper.
- Caelestia: rofi, rbw, rofi-rbw, wtype y pinentry gráfico.

Si algún paquete no está en los repos de Fedora ni en COPR, se instala con un
método documentado (cargo o pipx) y se anota en el README.

## Verificación esperada

- `hyprctl configerrors` sin errores en los tres perfiles.
- Lite en reposo: Pss de waybar + mako + fondo < 100 MB.
- Super+B escribe una contraseña en una terminal y en un campo de una app no
  navegador (por ejemplo, Thunderbird o WhatsApp), sin que el secreto quede en
  `cliphist list`.
- Una notificación normal y una crítica hacen el morph y vuelven al reloj.
- Cerrar la sesión del lab y entrar a caelestia: todo igual que antes.
- Pac-Man: activo, con ventanas, vacío, urgente y special se ven como en la tabla.
- Con `latam dvorak` (y `latam` en los teclados con Dvorak en firmware): Super+d/r/t/n mueven el foco, Super+Shift+D abre comunicación,
  y la capa de input-remapper escribe paréntesis, tilde y ç correctos.
- Lite con `notificaciones = "tarjeta"`: la isla no arranca y las notificaciones
  siguen apareciendo.

## Decisiones menores (mías, tras la revisión del builder)

- **Lab anidado:** fuera de alcance. Si se abre dentro de caelestia, comparte su
  D-Bus: mako no puede registrarse y los servicios de arranque correrían dos
  veces. El lab se diseña solo como sesión aparte en SDDM.
- **Varios monitores:** la isla y los menús aparecen en el monitor enfocado.
- **Modo proyectos:** busca repos en `~/Documentos/repos`.
- **`launcher.actions` de caelestia:** antes de escribirlas, verificar si
  reemplazan las acciones de fábrica o se suman a ellas. Si las reemplazan,
  copiar también las de fábrica.
- `PRODUCT.md` se actualiza: tres perfiles y rofi en lugar de fuzzel.

## Lo que queda al builder

- Nombres finales de archivos y carpetas dentro de `hypr/`.
- Cómo se encolan las notificaciones.
- Cómo rofi toma los colores de caelestia.
- Qué COPR usar en Fedora, después de verificar versiones.
- Fondo de pantalla ligero (swaybg, hyprpaper u otro).
- Valores exactos de radios, tamaños y tiempos de animación, con los bocetos como
  referencia.

## Fases sugeridas

1. Núcleo compartido + perfil caelestia (atajos, Bitwarden, migración de
   overwrites). Esto ya da valor en la máquina actual.
2. Lab en CachyOS: sesión SDDM, waybar, rofi, colores, reposición de funciones
   de caelestia.
3. Isla de notificaciones (hecha, con Quickshell) y modo Despierto.
4. Lite en Fedora (laptop), input-remapper y modo Mochila; después, la PC del trabajo
   (salida de ML4W).
5. Más adelante, fuera de este diseño: explorar la opción 2 dentro del lab;
   Thunderbird.
