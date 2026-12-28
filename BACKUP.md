# Respaldo de configuración personal

Actualizado: 2026-11-05.

`home/` replica las rutas relativas a `/home/d4n`. Incluye configuraciones de Codex, Claude, Gemini, OpenCode, skills compartidas y propias, shells, Git, Kitty, Yazi, Nix, htop, Thonny, preferencias de Warp y un script local. Los archivos de skills se conservan completos; los enlaces de shells se guardan como contenido.

Los archivos tradicionales `.gitconfig`, `.tmux.conf`, `zshrc` y `kitty.conf` también están actualizados. El resto del contenido anterior del repositorio se conserva.

## Restauración

El escritorio, tmux y hyprghost se restauran con `./install.sh` (ver [README](README.md#instalar-un-equipo)). Lo demás, a mano:

Seleccionar los archivos necesarios de `home/` y copiarlos a la misma ruta relativa en el usuario destino. Revisar las rutas absolutas y los comandos antes de restaurar. Crear previamente una copia de la configuración de destino. Los archivos con `REPLACE_LOCALLY` requieren completar localmente sus valores de autenticación o entorno; no guardar esos valores en Git.

Las skills compartidas se encuentran en `home/.agents/skills/`. Recrear los enlaces que se necesiten desde Claude. Los plugins de tmux, skills de Gemini y grupos sincronizados de Claude figuran en `backup-inventory.json`; reinstalarlos desde sus fuentes. Los inventarios de plugins de Claude se incluyen en su directorio de configuración.

## Exclusiones

Se excluyen Fish, Hyprland, Rofi, Waybar, Wlogout y la configuración del escritorio/ML4W. No se copian credenciales, claves SSH/GPG, sesiones, historiales, bases de datos, cachés, binarios, plugins descargados ni `node_modules`. `~/.claude.json` se omite porque mezcla estado y datos de autenticación. Warp `settings.toml` se omite porque su formato original no es TOML estándar; se conservan sus preferencias JSON.

La configuración de Yazi ya contiene un error de sintaxis TOML en el origen y se conserva tal cual. Este respaldo no corrige la configuración activa.

El cambio preexistente en `nixvim/config/plugins/temas.nix` no forma parte de esta actualización.
