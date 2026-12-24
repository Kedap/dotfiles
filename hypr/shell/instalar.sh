#!/usr/bin/env bash
# Instala el lab o la lite: paquetes, letras y la entrada para la pantalla de inicio.
# No toca ~/.config/hypr: la sesión que ya tengas sigue ahí. Se puede repetir.
# Uso: hypr/shell/instalar.sh lite|lab     (pide sudo; dnf o pacman confirman antes)
set -euo pipefail
repo=$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)
perfil=${1:-}
case $perfil in lab | lite) ;; *) echo "uso: instalar.sh lite|lab" >&2; exit 2 ;; esac
case $repo in *[[:space:]\|]*) echo "La ruta del repo no puede llevar espacios: $repo" >&2; exit 1 ;; esac

if command -v dnf >/dev/null; then
  # Fedora no trae Hyprland, y su matugen es demasiado viejo. Este COPR es de un particular.
  # bubblewrap y glycin: sin ellos, waybar no dibuja los iconos SVG.
  if ! dnf -q repolist --enabled | grep -F 'copr:copr.fedorainfracloud.org:lionheartp:Hyprland' >/dev/null; then
    sudo dnf install -y 'dnf-command(copr)'
    sudo dnf copr enable lionheartp/Hyprland
  fi
  sudo dnf install hyprland hyprlock hypridle hyprpicker hyprpolkitagent xdg-desktop-portal-hyprland matugen \
    waybar mako rofi swaybg cliphist wl-clipboard wtype grim slurp rbw gammastep geoclue2 playerctl jq \
    ImageMagick fzf fish kitty tmux qalculate libnotify pulseaudio-utils nm-connection-editor pavucontrol \
    brightnessctl ddcutil python3-gobject at-spi2-core pinentry-gnome3 bubblewrap glycin-loaders librsvg2 pipx gnome-keyring btop Thunar lua curl xdg-user-dirs
  # Solo si los ofrecen los repositorios habilitados en este equipo.
  sudo dnf install --skip-unavailable gpu-screen-recorder tela-icon-theme
  # rofi-rbw 1.7 necesita el campo uris de rbw list --raw (desde 1.15).
  export PATH="$HOME/.local/bin:$PATH"
  if ! printf '%s\n' 1.15.0 "$(rbw --version | cut -d' ' -f2)" | sort -VC; then
    if [ "$(uname -m)" = x86_64 ] && [ ! -e "$HOME/.local/bin/rbw" ] && [ ! -e "$HOME/.local/bin/rbw-agent" ]; then
      (
        tmp=$(mktemp -d)
        trap 'rm -rf "$tmp"' EXIT
        cd "$tmp"
        curl -fsSL --proto '=https' -o rbw.tar.gz https://github.com/doy/rbw/releases/download/1.15.0/rbw_1.15.0_linux_amd64.tar.gz
        echo 'd8174b0aeaccbcd80322ca41fb48bf2dbad8fc4d5d9c509c42bbb46d5e195395  rbw.tar.gz' | sha256sum -c -
        tar -xzf rbw.tar.gz rbw rbw-agent
        # El agente anterior debe cerrarse con su propio cliente antes del cambio.
        if [ -S "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/rbw/socket" ]; then
          timeout 10 /usr/bin/rbw stop-agent
        fi
        install -Dm755 -t "$HOME/.local/bin" rbw rbw-agent
      )
    else
      echo 'Para usar Bitwarden, actualiza rbw y rbw-agent a 1.15 o superior.' >&2
    fi
  fi
  command -v rofi-rbw >/dev/null || pipx install rofi-rbw
elif command -v pacman >/dev/null; then
  sudo pacman -S --needed hyprland hyprlock hypridle hyprpicker hyprpolkitagent xdg-desktop-portal-hyprland matugen \
    waybar mako rofi swaybg cliphist wl-clipboard wtype grim slurp gpu-screen-recorder rbw rofi-rbw gammastep playerctl jq \
    imagemagick fzf fish kitty tmux libqalculate libnotify libpulse nm-connection-editor pavucontrol \
    brightnessctl ddcutil python-gobject at-spi2-core pinentry gnome-keyring btop thunar lua curl
else
  echo "Solo sé instalar con dnf o pacman." >&2; exit 1
fi

letras="$HOME/.local/share/fonts"
mkdir -p "$letras"
if ! fc-list : family | grep -F 'Google Sans Flex' >/dev/null; then
  curl -fL --proto '=https' -o "$letras/GoogleSansFlex.ttf" \
    'https://raw.githubusercontent.com/google/fonts/main/ofl/googlesansflex/GoogleSansFlex%5BROND%2Copsz%2Cslnt%2Cwdth%2Cwght%5D.ttf'
fi
if ! fc-list : family | grep -F 'CaskaydiaCove Nerd Font Propo' >/dev/null ||
   ! fc-list : family | grep -F 'CaskaydiaCove Nerd Font Mono' >/dev/null; then
  mkdir -p "$letras/CaskaydiaCove"
  curl -fL --proto '=https' https://github.com/ryanoasis/nerd-fonts/releases/latest/download/CascadiaCode.tar.xz |
    tar -xJ -C "$letras/CaskaydiaCove"
fi
fc-cache -f "$letras"

DOTFILES="$repo" Hyprland --verify-config --config "$repo/hypr/shell/$perfil.lua"
sed "s|@REPO@|$repo|g" "$repo/hypr/comun/rofi/bitwarden.desktop" |
  install -Dm644 /dev/stdin "${XDG_DATA_HOME:-$HOME/.local/share}/applications/hypr-bitwarden.desktop"
sed "s|@REPO@|$repo|g" "$repo/hypr/sesiones/hyprland-$perfil.desktop" |
  sudo install -Dm644 /dev/stdin "/usr/local/share/wayland-sessions/hyprland-$perfil.desktop"
echo "Listo. Cierra la sesión y elige «Hyprland ($perfil)»."
