# Escritorio unificado: instalador, equipos, centro de control, agentes y agenda

Fecha: 2026-12-27. Estado: aprobado.

## Para qué

Reinstalar un equipo sin pasos a mano y atender lo cotidiano (red, energía, agentes, reuniones)
desde la isla, sin entrar a tmux ni a otras apps.

## Fuera de alcance

- Selector de temas sincronizados.
- Cambiar `~/.config/hypr` o la sesión de ML4W.
- Guardar en el repo direcciones, correos, temas de ntfy o claves: `dotfiles` es público.

## Enfoques

| Decisión | Elegido | Descartado |
| --- | --- | --- |
| Agenda | Copia sin conexión de Thunderbird, en solo lectura | Dirección secreta iCal: añade una clave que cuidar |
| Equipo | Nombre elegido al instalar | Hostname: Fedora deja `fedora` en todos |
| Paneles | Ampliar la isla que ya existe | Otra app de Quickshell: más memoria y otro estilo |
| Instalador | `install.sh` en dotfiles que llama a los de hyprd4n | Mover todo a dotfiles: hyprd4n dejaría de instalarse solo |
| Mochila | `shell/bin/modo.sh`, que bloquea y vigila batería y calor | `mochila-mode` como segundo mecanismo |

## Partes

1. **Equipos.** `maquinas/{laptop,trabajo,externo}.lua` en dotfiles. Laptop y trabajo: Fedora, lite.
   Externo: Arch, lab. Cada uno declara perfil, distro, monitores, teclado, apps, tema de Kitty,
   animaciones e isla. `~/.config/hypr-shell/maquina.lua` enlaza al elegido y lo leen los dos perfiles.
   `lite-local.lua` sigue funcionando si no hay `maquina.lua`. Solo se llenan los datos conocidos.
2. **Instalador.** `./install.sh --maquina NOMBRE [--perfil P] [--simular] [--revisar]`. Perfil y distro
   salen del equipo. Se puede repetir; respalda lo que reemplaza en `~/.local/state/dotfiles`.
   `--simular` no escribe nada. `--revisar` lista lo que falta o cambió y sale con 1 si hay algo.
   sudo lo confirma la persona.
3. **Mochila única.** `modo.sh` es el mecanismo. `mochila-mode` queda como orden corta para SSH, usa el
   mismo tema de ntfy y migra el existente sin mostrarlo. Se retira la unidad de systemd.
4. **Centro de control.** El panel `controles` suma WiFi, Bluetooth, luz nocturna, Mochila, salida de
   audio, perfil de energía y fondos. Todo con teclado. Lo que no exista en el equipo no se dibuja.
5. **Agentes.** Panel `agentes`: estado, proyecto, rama, tiempo y últimas líneas; Enter salta al pane.
   Abajo, los escritorios abiertos de hyprghost con miniatura.
6. **Agenda.** Próxima reunión junto al reloj, cuenta atrás y botón de la videollamada (solo https y
   dominios conocidos). Sin copia sin conexión, no aparece nada y `--revisar` lo dice.
7. **Pruebas en GitHub** con cada push, las que no necesitan sesión gráfica.

## Restricciones

- La lite cuida la memoria: nada consulta en segundo plano salvo la agenda (cada minuto); los demás
  paneles leen solo mientras están abiertos.
- Lo que falte instalado no impide que arranque la sesión.
- Pruebas visuales en hyprghost, nunca en la sesión en uso. No bloquear ni suspender para probar.
- Commits separados por parte, primero hyprd4n y luego dotfiles.
