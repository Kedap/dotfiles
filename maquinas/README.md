# Equipos

Un archivo por equipo. `./install.sh --maquina NOMBRE` lo enlaza como
`~/.config/hypr-shell/maquina.lua`, y lo leen las sesiones lab y lite.
Para un equipo nuevo, copia uno y cámbiale el nombre. El repo es público: nada privado aquí.

| Opción | Valores | Sin ella |
| --- | --- | --- |
| `perfil` | `"lite"` o `"lab"`: la sesión que instala `install.sh` | obligatoria |
| `distro` | `"fedora"` o `"arch"` | obligatoria |
| `navegador` | orden de Super+W | lite: Firefox; lab: LibreWolf |
| `editor` | orden de Super+C, o `false` para dejarla libre | VSCodium o Neovim |
| `monitores` | lista de `{ output, mode, position, scale }` | se colocan solos |
| `teclado` | `{ kb_layout, kb_variant }` | `latam` con `dvorak` |
| `teclados` | por nombre: `{ ["mi-teclado"] = { kb_layout = "us" } }` | |
| `animaciones` | `"completas"`, `"cortas"` o `false` | lab: completas; lite: cortas |
| `kitty_tema` | `"ayu-mirage"` o `"kanagawa"` | colores habituales |
| `kitty_config_perfil` | `false` usa solo tu `~/.config/kitty` | la lite añade 90 % de opacidad |
| `isla` | `true` o `false` | sí en el lab, no en la lite |
| `isla_avisos_fijos` | `true`: los avisos de agentes esperan un clic | caducan |
| `isla_oido` | `true`: si el catálogo duda del género, decide el sonido | sí en lab, no en lite |

`hyprctl monitors` y `hyprctl devices` dicen los nombres. Si el archivo tiene un error,
la sesión abre con los valores del perfil y te avisa.
