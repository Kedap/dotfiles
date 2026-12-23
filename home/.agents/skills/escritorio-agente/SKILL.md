---
name: escritorio-agente
description: Ver y controlar programas gráficos de Linux (Wayland/Hyprland) en un escritorio oculto, sin quitarle al usuario el foco, el ratón ni el portapapeles. Úsalo para abrir una app o ventana, tomar capturas, escribir, pulsar teclas o hacer clic; para probar interfaces de escritorio, menús, barras o configuraciones de Hyprland; o cuando el usuario pida "computer use" o "mira cómo se ve". Para páginas web usa mejor la herramienta de navegador.
---

# Escritorio aparte para agentes

`escritorio-agente` abre un Hyprland oculto dentro del Hyprland del usuario. Tiene
su propio teclado, puntero, portapapeles y D-Bus. El usuario sigue trabajando
mientras tú ves y actúas ahí dentro.

No uses `grim`, `wtype`, `ydotool` ni `hyprctl dispatch` sobre la sesión del
usuario para probar cosas: le robarías teclas y foco mientras escribe.

## Ciclo de trabajo

```sh
escritorio-agente abrir                      # una vez; ~2 s
escritorio-agente ejecutar thunar ~/Descargas
sleep 1
escritorio-agente captura                    # imprime la ruta del PNG: ábrelo y míralo
escritorio-agente clic 420 180               # píxeles de la captura
escritorio-agente captura                    # comprueba el resultado
escritorio-agente cerrar                     # siempre, al terminar
```

Captura después de cada acción que cambie la pantalla. No supongas que un clic
funcionó: compruébalo.

## Órdenes

| Orden | Hace |
| --- | --- |
| `abrir [--config F.lua] [--tamano 1280x800] [--env K=V]` | abre el escritorio; `--config` prueba otra configuración de Hyprland |
| `ejecutar CMD…` | abre un programa y vuelve enseguida |
| `captura [ARCHIVO] [X,Y ANCHOxALTO]` | PNG de todo o de una región |
| `ventanas` | clase, título, posición y tamaño |
| `escribir "texto"` | escribe en la ventana con foco (acentos y ñ incluidos) |
| `tecla ctrl+shift+v` | `ctrl`, `shift`, `alt`, `super` + nombre XKB (`Return`, `Escape`, `Down`, `a`…) |
| `clic X Y [izq\|der\|doble]` | mueve el puntero y hace clic |
| `mover X Y` · `rueda N` | N > 0 baja, N < 0 sube |
| `mostrar` | enseña u oculta el escritorio en la pantalla del usuario |
| `env` | `eval "$(escritorio-agente env)"` en un subshell, para usar ahí `wl-paste`, `hyprctl`, `notify-send`… |
| `cerrar` | cierra todo lo de dentro |

Con varios agentes a la vez, pon `ESCRITORIO_AGENTE=nombre` en cada orden.

## Límites

- **No es una caja de seguridad.** Comparte los archivos, la red y las cuentas del
  usuario. Borrar, enviar, comprar o iniciar sesión tiene el mismo efecto que en
  su escritorio: pide permiso antes.
- No leas ni captures contraseñas, bóvedas ni chats reales. Para probar un gestor
  de contraseñas, usa datos falsos.
- Una app que ya está abierta en la sesión del usuario puede abrir la ventana
  allá (navegadores, editores). Usa un perfil aparte, por ejemplo
  `firefox --no-remote --profile "$(mktemp -d)"`.
- Las apps que solo funcionan con X11 no abren.
- Si algo no aparece, mira `$XDG_RUNTIME_DIR/escritorio-agente/agente/programas.log`
  y `log`.
- Solo sirve dentro de Hyprland ≥ 0.55. Necesita `grim`, `wtype` y Python 3.

## Alternativas

- [hyprcu](https://github.com/iamanishx/hyprcu): servidor MCP para Hyprland. Además
  lee la interfaz como texto (AT-SPI), útil para apps con formularios.
- Otros escritorios: `kwin-mcp` (KDE) y `deskwright` (GNOME) abren sesiones aisladas.
