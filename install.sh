#!/usr/bin/env bash
# Prepara un equipo: sesión de Hyprland, isla, M3Shapes, tmux, hyprghost, fondos y ajustes propios.
# Uso: ./install.sh --maquina laptop|trabajo|externo [--perfil lite|lab]
#      ./install.sh ... --simular    dice qué haría, sin escribir nada
#      ./install.sh --revisar        dice qué falta o cambió en este equipo; sale con 1 si hay algo
# Se puede repetir: solo hace lo que falta. Lo que reemplaza queda en ~/.local/state/dotfiles.
# No toca ~/.config/hypr. sudo y las transacciones de paquetes los confirmas tú.
set -uo pipefail
repo=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
sesiones=${SESIONES:-/usr/local/share/wayland-sessions}
export PATH="$HOME/.local/bin:$PATH"

maquinas() { (cd "$repo/maquinas" && printf '%s\n' *.lua | sed 's/\.lua$//' | paste -sd' '); }
uso() { sed -n '3,5s/^# *//p' "$repo/install.sh" >&2; echo "Equipos: $(maquinas)" >&2; exit 2; }
morir() { echo "install.sh: $1" >&2; exit 1; }

maquina='' perfil='' modo=instalar
while [ $# -gt 0 ]; do
  case $1 in
    --maquina) maquina=${2:-}; shift ;;
    --perfil) perfil=${2:-}; shift ;;
    --simular) modo=simular ;;
    --revisar) modo=revisar ;;
    *) uso ;;
  esac
  shift || uso
done
# Para revisar basta con el equipo que ya está enlazado
if [ -z "$maquina" ] && [ $modo = revisar ]; then maquina=$(basename "$(readlink "$config/hypr-shell/maquina.lua" 2>/dev/null)" .lua); fi
[[ $maquina =~ ^[a-z0-9-]+$ ]] && [ -f "$repo/maquinas/$maquina.lua" ] || uso
ajuste() { sed -n "s/^ *$1 = \"\([a-z]*\)\".*/\1/p" "$repo/maquinas/$maquina.lua" | head -n 1; } # sin lua: aún puede no estar
perfil=${perfil:-$(ajuste perfil)}
case $perfil in lite | lab) ;; *) uso ;; esac
distro=$(ajuste distro)
aqui=$(. "${OS_RELEASE:-/etc/os-release}" && echo " $ID ${ID_LIKE:-} ")
[[ $aqui == *" $distro "* ]] || morir "maquinas/$maquina.lua es para $distro y este equipo es$aqui"

# --- pasos: lo que comprueba si está, y lo que lo hace ---
respaldo="$HOME/.local/state/dotfiles/instalar-$(date +%Y%m%d-%H%M%S)"
guardar() { # quita RUTA de en medio; un enlace a este repo no guarda nada tuyo
  if [ -L "$1" ] && [[ $(readlink "$1") == "$repo"/* ]]; then rm "$1"; return; fi
  [ -e "$1" ] || [ -L "$1" ] || return 0
  local destino="$respaldo/${1#"$HOME"/}"
  mkdir -p "${destino%/*}" && mv -T -- "$1" "$destino" && echo "      respaldo: $destino"
}
enlaces=(
  "$config/hypr-shell/maquina.lua|maquinas/$maquina.lua"
  "$config/hypr-shell/mako-local.conf|home/.config/hypr-shell/mako-local.conf"
  "$HOME/.tmux.conf|home/.tmux.conf"
  "$HOME/.local/bin/tmux-agent|hypr/bin/tmux-agent"
  "$HOME/.local/bin/mochila-mode|hypr/bin/mochila-mode"
)
fondos=("$HOME/Wallpapers/diurno|wallpapers/diurno" "$HOME/Wallpapers/nocturno|wallpapers/nocturno")
estan() { local e; for e; do [ "$(readlink -f "${e%|*}")" = "$(readlink -f "$repo/${e#*|}")" ] || return 1; done; }
enlazar() {
  local e destino
  for e; do
    destino=${e%|*}
    estan "$e" && continue
    guardar "$destino" && mkdir -p "${destino%/*}" && ln -sT -- "$repo/${e#*|}" "$destino" || return 1
  done
}
viejos=("$config/hypr-shell/lite-local.lua" "$config/systemd/user/mochila-mode.service") # lo reemplazan maquina.lua y modo.sh

hay_submodulo() { [ -x "$repo/hypr/shell/instalar.sh" ]; }
submodulo() { git -C "$repo" submodule update --init hypr; }
hay_escritorio() {
  local p
  for p in Hyprland hyprlock hypridle waybar mako rofi matugen swaybg gammastep kitty tmux jq fish rbw rofi-rbw; do command -v $p >/dev/null || return 1; done
  grep -qs -- "$repo/hypr/shell/$perfil.lua" "$sesiones/hyprland-$perfil.desktop"
}
escritorio() { "$repo/hypr/shell/instalar.sh" "$perfil"; }
hay_isla() { command -v quickshell >/dev/null; }
isla() {
  # Las apps que abren los atajos, si las ofrecen los repositorios habilitados
  if [ "$distro" = fedora ]; then sudo dnf install --skip-unavailable quickshell thunderbird librewolf pear-desktop qrencode
  else sudo pacman -S --needed quickshell thunderbird qrencode; fi
}
hay_figuras() { [ -s "${XDG_DATA_HOME:-$HOME/.local/share}/hypr-shell/m3shapes/qml/M3Shapes/qmldir" ] || [ -d /usr/lib/qt6/qml/M3Shapes ]; }
figuras() {
  if [ "$distro" = fedora ]; then "$repo/hypr/shell/instalar-m3shapes.sh"; return; fi
  local aur; aur=$(command -v paru || command -v yay) || { echo '      Instala qt6-m3shapes desde AUR. Sin él, bloquea hyprlock.'; return 0; }
  "$aur" -S --needed qt6-m3shapes
}
hay_enlaces() { estan "${enlaces[@]}"; }
enlazar_todo() { enlazar "${enlaces[@]}"; }
hay_fondos() { estan "${fondos[@]}"; }
enlazar_fondos() { enlazar "${fondos[@]}"; }
sin_viejos() { local v; for v in "${viejos[@]}"; do if [ -e "$v" ] || [ -L "$v" ]; then return 1; fi; done; }
quitar_viejos() { local v; for v in "${viejos[@]}"; do guardar "$v" || return 1; done; systemctl --user daemon-reload 2>/dev/null; "$repo/hypr/bin/mochila-mode" migrar; }
hay_plugins() { # todos los de .tmux.conf
  local p
  for p in $(sed -n "s/^set -g @plugin '[^/]*\/\([^'#]*\).*/\1/p" "$repo/home/.tmux.conf"); do [ -d "$HOME/.tmux/plugins/$p" ] || return 1; done
}
plugins() {
  local tpm="$HOME/.tmux/plugins/tpm"
  [ -d "$tpm" ] || git clone -q --depth 1 https://github.com/tmux-plugins/tpm "$tpm" || return 1
  "$tpm/bin/install_plugins"
}
hay_hyprghost() { command -v hyprghost >/dev/null; }
hyprghost_() {
  local arq suma tmp rc
  case $(uname -m) in
    x86_64) arq=amd64 suma=7900570ba4d77cefceeca8273226520ce0e84a1e604256ad22c4f245ebf408de ;;
    aarch64) arq=arm64 suma=506b0b8b81dc87dda184659a5c69c629c241cab185c66908303de65e509e1354 ;;
    *) echo '      Sin binario para este procesador.'; return 0 ;;
  esac
  tmp=$(mktemp -d)
  curl -fsSL --proto '=https' -o "$tmp/hyprghost" "https://github.com/Kedap/hyprghost/releases/download/v0.1.0/hyprghost-linux-$arq" &&
    echo "$suma  $tmp/hyprghost" | sha256sum -c - >/dev/null &&
    install -Dm755 "$tmp/hyprghost" "$HOME/.local/bin/hyprghost"
  rc=$?; rm -rf "$tmp"; return $rc
}

fallos=0
paso() { # NOMBRE COMPRUEBA HACE
  if "$2"; then echo "bien  $1"; return; fi
  case $modo in
    simular) echo "haría $1" ;;
    revisar) echo "falta $1"; fallos=$((fallos + 1)) ;;
    instalar) echo "----  $1"; "$3" && "$2" || { [ "$3" = figuras ] && [ "$distro" != fedora ]; } || { echo "FALLÓ $1"; fallos=$((fallos + 1)); } ;;
  esac
}
echo "Equipo $maquina · $distro · Hyprland ($perfil)"
paso 'hyprd4n (submódulo hypr/)' hay_submodulo submodulo
paso 'Programas, letras y sesión en la pantalla de inicio' hay_escritorio escritorio
paso 'Quickshell, para la isla, y apps' hay_isla isla
paso 'M3Shapes: figuras del bloqueo' hay_figuras figuras
paso 'Ajustes del equipo, tmux y órdenes' hay_enlaces enlazar_todo
paso 'Fondos de día y de noche' hay_fondos enlazar_fondos
paso 'Sin restos de versiones anteriores' sin_viejos quitar_viejos
paso 'Plugins de tmux' hay_plugins plugins
paso 'hyprghost' hay_hyprghost hyprghost_
if [ $modo = revisar ] && aviso=$("$repo/hypr/shell/bin/proxima.py" revisar 2>/dev/null); [ -n "${aviso:-}" ]; then echo "aviso $aviso"; fi
[ $fallos = 0 ] || exit 1
if [ $modo = instalar ]; then
  echo "Listo. Cierra la sesión y elige «Hyprland ($perfil)»."
  echo 'A mano, porque son tuyos: rbw login · cuentas de Thunderbird · mochila-mode topic · claude mcp add -s user hyprghost -- hyprghost mcp'
fi
