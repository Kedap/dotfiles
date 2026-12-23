# Hyprland: tres perfiles

Diseño: `docs/superpowers/specs/2026-12-22-hyprland-tres-perfiles-design.md`.

| Perfil | Dónde | Qué es |
| --- | --- | --- |
| caelestia | CachyOS (laptop y escritorio) | caelestia tal cual, extendido solo por sus archivos de usuario |
| lab | sesión SDDM aparte en CachyOS | espacio libre para explorar (fase 2) |
| lite | Fedora (laptop y PC del trabajo) | el código del lab en modo ligero (fase 4) |

- `comun/`: lo compartido por los tres perfiles (tabla de atajos `atajos.lua`, rofi, wallpaper).
- `caelestia/`: `hypr-user.lua`, `hypr-vars.lua` y `shell.json`, que caelestia lee desde `~/.config/caelestia/`.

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
`caelestia/hypr-user.lua`.

| Atajo | Acción |
| --- | --- |
| Super+D/R/T/N | foco ← ↓ ↑ → |
| Ctrl+Super+D/R/T/N | mover la ventana ← ↓ ↑ → |
| Super+Return | terminal |
| Super+Shift+D | comunicación |
| Super+Shift+R | tareas |
| Super+Shift+N | panel lateral |
| Super+B | Bitwarden |

## Menús de rofi

`comun/rofi/menu.sh MODO` abre un modo. Un clic en un icono del riel cambia a ese
modo. En todos, Escape cierra y Enter sin resultados no hace nada.

| Modo | Enter o clic |
| --- | --- |
| `apps` | abre la app |
| `proyectos` | abre el repo en su sesión de tmux |
| `calc` | calcula; Enter otra vez copia el resultado |
| `emoji` | lo copia y lo escribe (busca en español, con o sin tildes) |
| `bitwarden` | copia la contraseña |
| `portapapeles` | pega la entrada, sea texto o imagen, con vista previa; Alt+D la borra |
| `sesion` | bloquear, suspender, salir, reiniciar o apagar; los tres últimos piden confirmación |
| `captura` (Print) | una tecla por opción: `a` área, `v` ventana, `p` esta pantalla, `e` todo el escritorio, `r` repetir la última área |
| `notificaciones` | historial (solo con mako, en el lab) |

Las capturas se copian y se guardan en `Imágenes/Capturas de pantalla`. Al elegir
un área, un clic sin arrastrar toma la ventana de debajo.

Necesitan además `python-gobject`, `libqalculate`, `cliphist`, `wtype`,
`grim`, `slurp` e `hyprpicker`. Los iconos de
las apps son [Tela](https://github.com/vinceliuice/Tela-icon-theme) (`Tela-dark`).
Los nombres de los emoji vienen de Unicode CLDR (`comun/rofi/emoji.LICENSE`).

## Bitwarden (Super+B)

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

En el lanzador (Ctrl+Super+L), `>` lista las acciones: Bitwarden, Proyectos,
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

## Lab

Sesión aparte de caelestia, en `shell/`. `shell/especiales.lua` tiene la tabla de
apps de cada special workspace: comunicación (Super+Shift+D) abre Thunderbird y
WhatsApp Web; música (Super+M), YouTube Music.

### Barra

`shell/waybar/config.jsonc` tiene los módulos y `shell/matugen/waybar.css` el
estilo, con los colores del fondo. Pac-Man es el workspace donde estás (gris si es
el del otro monitor), los fantasmas tienen ventanas y las bolitas están vacías. Un
fantasma azul que parpadea pide atención: no te cambia de workspace, vas con un clic.

| Módulo | Clic |
| --- | --- |
| Logo | lanzador |
| Agentes (solo si alguno espera) | va al pane del agente |
| Candado | bloquea Bitwarden |
| Volumen | silencia; la rueda cambia de 5 en 5 |
| Red | nm-connection-editor |

Memoria de referencia (Pss, un monitor): waybar 33 MB, swaybg 4 MB.

### WhatsApp con privacidad

`shell/bin/whatsapp.sh` usa un perfil propio de LibreWolf en
`~/.local/share/whatsapp-web`, así los chats no quedan en el navegador de siempre.
Para que nadie lea ni escriba si te alejas, activa el bloqueo de WhatsApp Web una
sola vez: Ajustes → Privacidad → Bloqueo de la aplicación, con contraseña y
bloqueo tras 1 minuto. Super+L bloquea toda la pantalla.

## Probar sin estorbar

[hyprghost](https://github.com/Kedap/hyprghost) abre un Hyprland oculto para probar
menús y configuraciones sin tocar la sesión en uso.
