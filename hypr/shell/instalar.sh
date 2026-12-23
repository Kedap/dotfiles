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
    brightnessctl python3-gobject pinentry-gnome3 bubblewrap glycin-loaders librsvg2 pipx gnome-keyring btop Thunar lua curl xdg-user-dirs
  # Solo si los ofrecen los repositorios habilitados en este equipo.
  sudo dnf install --skip-unavailable gpu-screen-recorder tela-icon-theme
  command -v rofi-rbw >/dev/null || pipx install rofi-rbw
elif command -v pacman >/dev/null; then
  sudo pacman -S --needed hyprland hyprlock hypridle hyprpicker hyprpolkitagent xdg-desktop-portal-hyprland matugen \
    waybar mako rofi swaybg cliphist wl-clipboard wtype grim slurp gpu-screen-recorder rbw rofi-rbw gammastep playerctl jq \
    imagemagick fzf fish kitty tmux libqalculate libnotify libpulse nm-connection-editor pavucontrol \
    brightnessctl python-gobject pinentry gnome-keyring btop thunar lua curl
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
sed "s|@REPO@|$repo|g" "$repo/hypr/sesiones/hyprland-$perfil.desktop" |
  sudo install -Dm644 /dev/stdin "/usr/local/share/wayland-sessions/hyprland-$perfil.desktop"
echo "Listo. Cierra la sesión y elige «Hyprland ($perfil)»."
