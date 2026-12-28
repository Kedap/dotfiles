# Mochila Mode

Conecta la laptop al hotspot del teléfono e inicia Tailscale en ambos equipos.
Es una sola Mochila: la del menú de sesión (Ctrl+Alt+Supr) y la de estas órdenes.

```sh
mochila-mode on
mochila-mode on 30 # se apaga sola a los 30 minutos
mochila-mode status
mochila-mode off
```

Con Hyprland abierto bloquea la pantalla, pasa a ahorro de energía, vigila batería y calor,
y termina al desbloquear. Sin escritorio solo impide que la laptop se suspenda. El detalle está
en el README de [hyprd4n](https://github.com/Kedap/hyprd4n#mochila).

## Abrir tmux desde Termux

Consulta la dirección con `tailscale ip -4` en la laptop. Con la clave
pública de Termux ya autorizada, conéctate al servidor y adjunta la sesión
existente de tmux. Cambia `USUARIO` y `IP_TAILSCALE` por los tuyos.

```sh
ssh -t -i ~/.ssh/id_ed25519_mochila USUARIO@IP_TAILSCALE tmux attach
```

En la primera conexión, compara la huella que muestra SSH con la que imprime
`ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` en la laptop. Dentro de
tmux, `Ctrl+Espacio` seguido de `a` abre el panel de agentes. Con `A`
mayúscula se abre el agente que más urge.

## Recibir avisos en Android

1. En la laptop, ejecuta `mochila-mode topic`. La primera ejecución crea un
   tema aleatorio guardado con permisos `600` en
   `~/.config/tmux-agent/ntfy.curl`.
2. En la app ntfy de Android, agrega ese tema en el servidor
   `https://ntfy.sh` y permite las notificaciones. Trata el tema como una
   contraseña. Quien lo conozca puede publicar o suscribirse.
3. Desde la laptop, ejecuta `mochila-mode test`. Luego activa el modo, cierra
   la tapa y vuelve a conectar desde Termux para probar el recorrido real.

Con el tema configurado y la **Mochila encendida**, el teléfono recibe un aviso cuando un agente
espera o termina, aunque tmux tenga el foco. Sin ella, los avisos se quedan en el escritorio. Hace falta internet en ese
momento; los fallos quedan en `~/.cache/tmux-agent.log`.

## Restaurar en Fedora

`./install.sh` enlaza `mochila-mode` y `tmux-agent` en `~/.local/bin` y pasa el tema de la
versión anterior al archivo nuevo. SSH se prepara a mano.

OpenSSH usa `/etc/ssh/sshd_config.d/00-mochila-mode.conf` con la siguiente
configuración. Ajusta la dirección según `tailscale ip -4` y `AllowUsers`
según la cuenta local.

```text
ListenAddress IP_TAILSCALE:22
AllowUsers USUARIO
AuthenticationMethods publickey
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AuthorizedKeysFile .ssh/authorized_keys_mochila
DisableForwarding yes
```

Guarda la clave pública del teléfono como una línea `restrict,pty ssh-ed25519 …`
en `~/.ssh/authorized_keys_mochila` con permisos `600`. En esta laptop,
`/etc/systemd/system/sshd.service.d/mochila-mode.conf` declara
`Wants=tailscaled.service` y `After=tailscaled.service` bajo `[Unit]`.
Valida con `sudo sshd -t` y comprueba con `sudo sshd -T` que quede una sola
dirección de escucha antes de habilitar `sshd`. La política de tu tailnet
debe permitir TCP/22 desde el teléfono hacia la laptop.
