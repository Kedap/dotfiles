# Hyprland: tres perfiles

Diseño: `docs/superpowers/specs/2026-12-22-hyprland-tres-perfiles-design.md`.

| Perfil | Dónde | Qué es |
| --- | --- | --- |
| caelestia | CachyOS (laptop y escritorio) | caelestia tal cual, extendido solo por sus archivos de usuario |
| lab | sesión SDDM aparte en CachyOS | espacio libre para explorar |
| lite | sesión aparte en GDM, Fedora (laptop y PC del trabajo) | el código del lab sin blur, sin isla y con animaciones cortas |

- `comun/`: lo compartido por los tres perfiles (tabla de atajos `atajos.lua`, `teclado.lua`, rofi, wallpaper).
- `shell/`: el escritorio del lab y la lite (Hyprland, barra, notificaciones, bloqueo, colores).
- `sesiones/`: las entradas del lab y la lite para la pantalla de inicio.
- `caelestia/`: `hypr-user.lua`, `hypr-vars.lua`, `shell.json` y `cli.json` (qué abren comunicación y música), que caelestia lee desde `~/.config/caelestia/`.

Los scripts y `hypr-user.lua` buscan el repo en `$DOTFILES`; si no está definida,
en `~/Documentos/repos/dotfiles`.

## Instalar el perfil caelestia

```sh
hypr/caelestia/instalar.sh
hyprctl reload && hyprctl configerrors
```

El instalador enlaza los tres archivos en `~/.config/caelestia/`. Si ya había un
archivo real, lo renombra a `<archivo>.respaldo-FECHA`. Correrlo otra vez no
cambia nada.

## Teclado y atajos

Hyprland usa `latam` con variante `dvorak`. Los teclados que ya hacen Dvorak en
su firmware necesitan una excepción, o escribirían Dvorak dos veces: al instalar
en otra máquina, busca su nombre con `hyprctl devices` y agrégalo a la lista de
`comun/teclado.lua`.

| Atajo | Acción |
| --- | --- |
| Super+D/R/T/N | foco ← ↓ ↑ → |
| Ctrl+Super+D/R/T/N | mover la ventana ← ↓ ↑ → |
| Super+Return | terminal |
| Super+Shift+D | comunicación |
| Super+Shift+R | tareas |
| Super+Shift+N | panel lateral |
| Super+B | Bitwarden |
| Super+H | lanzador |
| Super+G | chats de WhatsApp |
| Super+A | agendar una reunión |

## Menús de rofi

`comun/rofi/menu.sh MODO` abre un modo. Un clic en un icono del riel cambia a ese
modo; con el teclado, **Ctrl+1…6** va directo (apps, proyectos, calculadora, emoji,
Bitwarden, portapapeles) y **Ctrl+Tab** / **Ctrl+Shift+Tab** pasa al siguiente o al
anterior. En todos, Escape cierra. Enter sin resultados no hace nada, salvo en `whatsapp`, que busca el nombre.

| Modo | Enter o clic |
| --- | --- |
| `apps` | abre la app; las que más usas salen primero |
| `proyectos` | abre el repo en su sesión de tmux; si es nueva, con tres paneles (grande, abajo y columna derecha) |
| `calc` | calcula; Enter otra vez copia el resultado |
| `emoji` | lo copia y lo escribe (busca en español, con o sin tildes); flechas o Ctrl+d/r/t/n para moverse |
| `bitwarden` | copia la contraseña |
| `whatsapp` (Super+G) | abre el chat, con el cursor en el mensaje; Alt+A le pone un apodo |
| `agenda` (Super+A) | frase con huecos «Junta con Ana mañana a las 12pm por 1 hora»: Tab y Enter pasan de hueco y Shift+Tab regresa; un hueco vacío toma lo que muestra, que es lo que más usas. Añade el enlace copiado (Alt+E lo quita) y la abre en Thunderbird para guardarla |
| `portapapeles` | pega la entrada, sea texto o imagen, con vista previa; Alt+D la borra |
| `sesion` | bloquear, suspender, Despierto (lab y lite), salir, reiniciar o apagar; los tres últimos piden confirmación |
| `captura` (Print) | una tecla por opción: `a` área, `v` ventana, `p` esta pantalla, `e` todo el escritorio, `r` repetir la última área; `g` grabar un área, `t` esta pantalla, `s` con sonido |
| `notificaciones` | historial (solo con mako; el lab usa la isla) |

Las capturas se copian y se guardan en `Imágenes/Capturas de pantalla`. Al elegir
un área, un clic sin arrastrar toma la ventana de debajo.

Las grabaciones van a `Vídeos/Grabaciones` y, al terminar, el archivo queda copiado para
pegarlo en un chat. Se terminan con Print y `g`, o con un clic en el punto rojo de la barra
(lab y lite). Necesitan `gpu-screen-recorder`. Sin él, el menú no las ofrece.

Necesitan además `python-gobject`, `libqalculate`, `cliphist`, `wtype`,
`grim`, `slurp` e `hyprpicker`. Los iconos de
las apps son [Tela](https://github.com/vinceliuice/Tela-icon-theme) (`Tela-dark`).
Los nombres de los emoji vienen de Unicode CLDR (`comun/rofi/emoji.LICENSE`).

## Bitwarden (Super+B)

En Lite y Lab, **Super+B** abre la bóveda. También puedes abrir el lanzador
con **Super+H** y pulsar **Ctrl+5** o buscar **Bitwarden**.
La sintaxis `>` pertenece al lanzador de Caelestia.

Con rofi-rbw 1.7 usa rbw y rbw-agent 1.15 o posteriores. Si el paquete de
Fedora x86_64 es anterior, el instalador descarga la versión 1.15 oficial,
verifica su SHA-256 y la instala en `~/.local/bin` si no hay otra copia local.

```sh
sudo pacman -S rofi rbw rofi-rbw wtype wl-clipboard jq pinentry
rbw config set email TU_CORREO
rbw config set base_url https://TU_SERVIDOR
rbw config set lock_timeout 900
rbw config set pinentry pinentry-gnome3
rbw login && rbw sync
```

El correo y el servidor quedan solo en la config local de rbw; no se versionan.

| Tecla | Hace |
| --- | --- |
| Enter | copia la contraseña; se borra a los 30 s y no entra en cliphist |
| Alt+Enter | escribe usuario, Tab y contraseña |
| Clic en una fila | lo mismo que Enter; un clic fuera cierra |
| Alt+1 / Alt+2 / Alt+3 | escribe usuario / contraseña / TOTP |
| Alt+S | sincroniza con el servidor |
| Ctrl+R / Ctrl+T | baja / sube en la lista |

Si la entrada tiene TOTP, al escribir la contraseña rofi-rbw copia el código al
portapapeles, para pegarlo en el paso siguiente.

## Lanzador de caelestia

En el lanzador (Super+H), `>` lista las acciones: Bitwarden, Proyectos,
Bloquear bóveda y las de caelestia. `launcher.actions` **reemplaza** la lista de
fábrica, por eso `shell.json` incluye también las 13 originales (caelestia-shell
2.6.0). Si una actualización agrega acciones nuevas, hay que copiarlas aquí. Los
`\u0001` de los nombres son las marcas de traducción de caelestia.

Los ajustes que cambies desde la interfaz de caelestia se guardan en este
`shell.json` a través del enlace y aparecerán en `git diff`.

### Pac-Man en los espacios de trabajo (opcional, apagado)

Para activarlo, agrega esto a `shell.json`: Pac-Man en el espacio activo,
fantasma en los ocupados y bolita en los vacíos.

```json
"bar": { "workspaces": {
  "label": "●",
  "occupiedLabel": "\udb80\udea0",
  "activeLabel": "\udb82\udfaf"
} }
```

## Volver atrás

```sh
hypr/caelestia/instalar.sh --deshacer
hyprctl reload
```

Quita los enlaces y restaura el respaldo más reciente de cada archivo.

## Lab y lite

Sesiones aparte: no tocan `~/.config/hypr`, ni caelestia ni ML4W. Si algo se rompe,
vuelves a la sesión de antes desde la pantalla de inicio.

### Instalar

```sh
git clone https://github.com/Kedap/dotfiles ~/Documentos/repos/dotfiles
cd ~/Documentos/repos/dotfiles
hypr/shell/instalar.sh lite   # o lab
```

El instalador añade los paquetes y las fuentes Google Sans Flex y CaskaydiaCove Nerd Font.
Verifica la configuración Lua antes de registrar la sesión. En GDM, cierra sesión,
selecciona tu usuario y abre el engrane para elegir **Hyprland (lite)**. La opción
**Hyprland** sigue usando tu configuración habitual. Conserva el repositorio en
su ruta porque la entrada carga `hypr/shell/lite.lua` directamente.

Para quitar solo la entrada lite, ejecuta
`sudo rm /usr/local/share/wayland-sessions/hyprland-lite.desktop`.

- En **Fedora 44 y 45** se usa el COPR `lionheartp/Hyprland`, mantenido por un particular.
  El instalador pide también `gpu-screen-recorder` y `tela-icon-theme` si están en
  los repositorios habilitados. Si aún usas ML4W con archivos `.conf`, revisa la
  compatibilidad con Lua antes de actualizar el compositor que comparten las sesiones.
- **Isla y letras animadas del bloqueo:** necesitan `quickshell` (está en ese COPR) y
  `qt6-m3shapes` (solo en AUR; sin él bloquea hyprlock).
- **Bitwarden:** `rbw config set email …` y `rbw config set base_url …`, y después
  `rbw login`. Esos datos no van en el repo.
- **Fondos** en `~/Wallpapers/diurno` y `~/Wallpapers/nocturno`. Si falta
  `~/Wallpapers`, se usan las carpetas de `wallpapers/` del repositorio.

### PC del trabajo

La lite usa [Bibata Modern Ice](https://github.com/ful1e5/Bibata_Cursor) a 24 px.
Kitty carga tu configuración habitual y aplica un 90 % de opacidad en las ventanas
nuevas desde `shell/kitty/kitty.conf`.

En el USB BY Tech y el teclado virtual de input-remapper, `lite.lua` usa
`es(dvorak)` como ML4W. La tecla física `{` seguida de una vocal la acentúa.
AltGr con `´` y `+` escribe `[` y `]`. AltGr con las dos teclas a la derecha
de la Ñ escribe `{` y `}`. Los Corne siguen con su distribución de firmware.

Super+W abre Firefox Developer Edition, que el instalador no incluye. Está en el
[repositorio RPM de Mozilla](https://support.mozilla.org/en-US/kb/install-firefox-linux)
como `firefox-devedition`. WhatsApp sigue usando LibreWolf.

### Teclado de la laptop

La capa de `<>` y AltGr (flechas, paréntesis, Esc) es de input-remapper:

```sh
sudo dnf install input-remapper && sudo systemctl enable --now input-remapper
mkdir -p ~/.config && ln -s "$PWD/input-remapper" ~/.config/input-remapper-2
```

El preset `superTeclas` se carga solo al entrar, en el teclado integrado y en el USB.
Con Vial no hace falta instalarlo.

### Atajos

Los de arriba, más los de caelestia (`comun/atajos.lua` tiene la lista completa):

| Atajo | Acción |
| --- | --- |
| Super+H · Super+V · Super+Punto · Ctrl+Alt+Supr | apps · portapapeles · emoji · sesión |
| Print · Print y luego A · Super+Shift+C | menú de capturas · área · color |
| Super+Q · F · Alt+F · Espacio · P | cerrar · pantalla completa · maximizar · flotar · fijar |
| Super+Shift+S · Super+S · Ctrl+Super+Shift+↓ | enviar la ventana al espacio especial · mostrarlo u ocultarlo · devolver la ventana al escritorio actual |
| Super+1…0 · Super+Shift+1…0 · Super+Alt+1…0 | ir · mandar la ventana sin seguirla · llevarla |
| Ctrl+Super+1…0 | el mismo lugar en otro grupo de diez |
| Super+Shift+D · M · Shift+R · S · Ctrl+Shift+Esc | comunicación · música · tareas · special · btop |
| Super+W · C · E · Return | LibreWolf (en la lite, Firefox Developer Edition) · editor · Thunar · kitty |
| Super+L · Super+Shift+L | bloquear · suspender |
| Ctrl+Alt+C | borrar las notificaciones (el historial se abre con un clic en el reloj) |

### Fondo y colores

`shell/bin/fondo.sh IMAGEN` cambia el fondo y saca de él los colores de la barra,
los menús, los avisos, los bordes y el bloqueo; con `'#rrggbb'` cambia solo los
colores. Cada 3 horas toma una imagen de `~/Wallpapers/diurno` o `nocturno`, y otra
distinta para el bloqueo, que lleva sus propios colores. `fondo.sh --bloqueo IMAGEN`
cambia solo la del bloqueo, hasta el siguiente cambio. Las
plantillas están en `shell/matugen/`.

### Apps de cada special

La tabla de `shell/especiales.lua` indica qué abre cada atajo. Super+Shift+D
abre WhatsApp a todo el ancho. La lite abre también Thunderbird: WhatsApp queda a la
izquierda (62 %) y el correo a la derecha (38 %). En el lab, si abres Thunderbird por
tu cuenta, va al mismo espacio con ese reparto.
Super+M abre [Pear Desktop](https://github.com/pear-devs/pear-desktop) (YouTube Music), si está
instalado `pear-desktop`.

Para guardar una ventana de Chrome, enfócala y pulsa Super+Shift+S. Usa Super+S
desde cualquier escritorio para verla. Solo se mueve la ventana que elegiste.

### Despierto

Para leer, presentar o ver algo largo: la pantalla no se apaga ni se bloquea sola y el
equipo no se duerme. Se enciende en el menú de sesión (Ctrl+Alt+Supr) y sale una taza
en la barra; un clic en ella, o «Dejar dormir» en el menú, lo apaga. También termina al
cerrar la sesión o al elegir Suspender. Cerrar la tapa sigue suspendiendo la laptop.

### Mochila

La laptop sigue trabajando con la tapa cerrada, para entrar por SSH desde el teléfono; en
el trabajo sirve para dejar la PC encendida y bloqueada. Está en el menú de sesión:

- Antes revisa Tailscale, SSH, la batería y que llegue un aviso de prueba al teléfono.
  Si falta algo lo dice, y puedes activarla igual.
- Bloquea, apaga la pantalla y pasa al perfil de ahorro. **Termina al desbloquear.**
- Los agentes avisan siempre, aunque su terminal tuviera el foco.
- Avisa al 20 % de batería y suspende al 10 %. También suspende si el procesador pasa
  2 minutos a 85 °C o más (`MOCHILA_TEMP`): en una mochila casi no hay ventilación.

Se prepara una vez:

```sh
sudo systemctl enable --now sshd tailscaled
# El punto de acceso del teléfono: que se conecte solo y no duerma el wifi
nmcli connection modify NOMBRE connection.autoconnect yes connection.autoconnect-priority 10 802-11-wireless.powersave 2
# Los hooks de los agentes usan esta ruta
mkdir -p ~/.local/bin && ln -sf "$PWD/home/.local/bin/tmux-agent" ~/.local/bin/tmux-agent
# Avisos: elige un tema largo e imposible de adivinar; quien lo sepa puede leerlos
mkdir -p ~/.config/tmux-agent
echo "url = \"https://ntfy.sh/agentes-$(head -c 15 /dev/urandom | base32 | tr A-Z a-z)\"" > ~/.config/tmux-agent/ntfy.curl
chmod 600 ~/.config/tmux-agent/ntfy.curl
```

El nombre del tema funciona como contraseña: no lo publiques. En el teléfono, instala ntfy y
suscríbete al mismo tema; en Android basta con escanear este código:

```sh
sed -n 's/^url = "https\(.*\)"$/ntfy\1/p' ~/.config/tmux-agent/ntfy.curl | tr -d '\n' | qrencode -t ansiutf8
```

 `hypr/shell/bin/modo.sh revisar`
lo prueba todo sin activar nada.

`mochila-mode on 30` (`home/.local/bin/`) es aparte: ignora la tapa durante unos minutos y
funciona sin escritorio, pero no bloquea, no vigila batería ni temperatura, y no avisa si la
terminal del agente tiene el foco.

### Bloqueo

La pantalla se bloquea a los 5 minutos y antes de suspender; se apaga a los 5:30.
No suspende sola. Muestra tu foto (`~/.face`), la distribución del teclado y una línea con la
batería, el modo activo y cuántos agentes esperan o terminaron. En el lab añade la
canción con sus controles y el número de notificaciones nuevas, nunca su contenido.

Cada letra entra como un polígono distinto (`shell/quickshell/bloqueo.qml`, con
`qt6-m3shapes`). Si Quickshell no carga o se cae, la pantalla sigue cerrada y entra
hyprlock, que es también el que se usa sin Quickshell. Si algo se atasca: Ctrl+Alt+F3, inicia sesión
y `pkill -f bloqueo.qml` te deja en hyprlock.

### Barra

`shell/waybar/config.jsonc` tiene los módulos y `shell/matugen/waybar.css` el
estilo. Los dibujos están en `shell/waybar/iconos/`, en tonos pastel que `fondo.sh`
acerca al color del fondo (`shell/matugen/iconos.sed`); otro concepto es otra
carpeta con los mismos nombres. Pac-Man es el workspace donde estás (rosa y con moño
si es el del otro monitor), los fantasmas tienen ventanas y las bolitas están vacías.
Un fantasma azul que parpadea pide atención: no te cambia de workspace, vas con un
clic. Mensajes, música, btop y tareas tienen su símbolo mientras estén abiertos.

Las notificaciones salen encima del reloj. Para eso waybar no reserva su espacio:
lo deja `gaps_out` en `shell/nucleo.lua`. El logo es un fantasma con sombrero en el
lab y unas cerezas en la lite.

| Módulo | Clic |
| --- | --- |
| Logo | lanzador |
| Agentes (solo si alguno espera) | va al pane del agente |
| Candado | bloquea Bitwarden |
| Bandeja (Discord y demás) | abre la app; el clic derecho, su menú |
| Sol | con la isla, panel de volumen y brillo; la rueda cambia el brillo de esa pantalla |
| Volumen | silencia; la rueda cambia de 5 en 5; con la isla, el clic derecho abre el panel |
| Red | nm-connection-editor |

El aviso de espera se retira solo cuando ese agente continúa, termina o se
cierra su panel de tmux. Si ya lo estás viendo, aparece sin sonido ni aviso al
teléfono. Puedes descartar el aviso a mano y la barra seguirá indicando la espera.

Las teclas de brillo y la rueda sobre el sol van de 5 en 5 y cambian la pantalla donde
estás (`shell/bin/brillo.sh`): la de la laptop con `brightnessctl` y una externa con
`ddcutil`. El 0 % es tenue, nunca apagado, y el recorrido es más fino con poca luz. El
monitor tiene que admitir DDC/CI, que a veces hay que activar en su propio menú; se
comprueba con `ddcutil detect`. Si no lo admite, como muchas teles, cambia la de la laptop.

Memoria de referencia (Pss, un monitor): waybar 33 MB, swaybg 4 MB.

### Isla

En el lab, el centro de la barra es una isla de Quickshell (`shell/quickshell/isla.qml`)
que se transforma. Es también el servidor de notificaciones; sin Quickshell se usan
mako y el reloj de waybar, como en la lite.

| Dónde | Acción |
| --- | --- |
| Clic en el reloj | historial, con botones para silenciar y borrar |
| Clic en la canción | carátula, controles, avance y letra; el clic central pausa. Se adelanta arrastrando la baya, con ←→ (5 s) o con un clic en un verso; Espacio pausa |
| Clic en el sol | volumen y brillo de cada pantalla: se arrastra a Pac-Man, o rueda (2 en 2), o flechas (1 en 1; con Shift, 10); clic en el altavoz silencia |
| Cambiar volumen o brillo | la isla lo enseña un momento; también se puede arrastrar ahí |
| Clic en un aviso | abre la app si lo permite; si no, lo descarta (clic derecho, siempre) |
| Escape o clic fuera | cierra el panel |

Con un panel abierto, los avisos salen en una burbuja debajo y no te quitan los controles.

La letra viene de [LRCLIB](https://lrclib.net) (`shell/bin/letras.sh`): al abrir el panel de
música se le mandan el título, el artista, el álbum y la duración. Lo encontrado se guarda en
`~/.cache/hypr-shell/letras`.

Algunos reproductores, como SimpMusic, no publican en Linux ni la duración ni por dónde van: la
duración sale de LRCLIB y el avance lo cuenta la isla (por eso lleva «~»). Si adelantas dentro
del reproductor, toca el verso que suena para volver a cuadrarlo.

`shell/bin/isla.sh si` o `no` la enciende o la quita al momento y lo recuerda en ese
equipo (`~/.config/hypr-shell/isla`). Sin elegir: sí en el lab, no en la lite.

Las bolitas que se come Pac-Man son el tiempo que le queda al aviso; con el puntero encima se
detiene. Los avisos de los agentes van en lila y un clic lleva a su terminal; el rojo queda
para lo grave. Las críticas esperan un clic. Memoria con un monitor (Pss): 143 MB con la isla y
33 MB con mako, contando barra y fondo.

### WhatsApp con privacidad

`shell/bin/whatsapp.sh` usa un perfil propio de LibreWolf en
`~/.local/share/whatsapp-web`, así los chats no quedan en el navegador de siempre.
Para que nadie lea ni escriba si te alejas, activa el bloqueo de WhatsApp Web una
sola vez: Ajustes → Privacidad → Bloqueo de la aplicación, con contraseña y
bloqueo tras 1 minuto. Super+L bloquea toda la pantalla.

Super+G lista los chats con apodo y luego los recientes. Escribe para filtrar, con o sin
tildes, y Enter abre el chat con el cursor en el mensaje. Si no está en la lista, escribe su
nombre completo y Enter lo busca en WhatsApp; cuando no hay una coincidencia única, quedan los
resultados para elegir.

**Alt+A** pone, cambia o quita (dejándolo vacío) el apodo del chat señalado. Se guardan en
`~/.config/hypr-shell/alias-whatsapp`, uno por línea, y también puedes editarlos a mano:

```
mamá = María Pérez
```

La lista guarda hasta 100 nombres, nunca mensajes, en `~/.local/state/hypr-rofi/chats` (solo tú
puedes leerla). Se actualiza al pulsar Super+G con WhatsApp abierto y crece con el uso; para
vaciarla, borra el archivo. El primer arranque de WhatsApp puede tardar más de 20 s.

## Probar sin estorbar

[hyprghost](https://github.com/Kedap/hyprghost) abre un Hyprland oculto para probar
menús y configuraciones sin tocar la sesión en uso.
