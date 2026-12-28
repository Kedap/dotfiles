#!/usr/bin/env bash
# Pruebas de install.sh en un repo y un HOME de mentira. No instala nada.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d); export TMP
trap 'rm -rf "$TMP"' EXIT
exec </dev/null
fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
R="$TMP/repo"; H="$TMP/home"
mkdir -p "$R"/{hypr/shell,hypr/bin,wallpapers/diurno,wallpapers/nocturno,home/.config} "$H" "$TMP"/{bin,sesiones}
cp "$ROOT/install.sh" "$R/"; cp -r "$ROOT/maquinas" "$R/"; cp "$ROOT/home/.tmux.conf" "$R/home/"; cp -r "$ROOT/home/.config/hypr-shell" "$R/home/.config/"
guion() { printf '#!/bin/bash\n%s\n' "$2" >"$1"; chmod +x "$1"; }
guion "$R/hypr/shell/instalar.sh" 'echo "instalar $*" >>"$TMP/log"; echo "Exec=x --config '"$R"'/hypr/shell/$1.lua" >"$TMP/sesiones/hyprland-$1.desktop"'
guion "$R/hypr/shell/instalar-m3shapes.sh" 'echo m3shapes >>"$TMP/log"; mkdir -p "$HOME/.local/share/hypr-shell/m3shapes/qml/M3Shapes"; echo x >"$HOME/.local/share/hypr-shell/m3shapes/qml/M3Shapes/qmldir"'
guion "$R/hypr/bin/mochila-mode" 'echo "mochila $*" >>"$TMP/log"'; guion "$R/hypr/bin/tmux-agent" ':'
mkdir -p "$R/hypr/shell/bin"; guion "$R/hypr/shell/bin/proxima.py" 'exit 0'
for p in Hyprland hyprlock hypridle waybar mako rofi matugen swaybg gammastep quickshell kitty tmux jq fish rbw rofi-rbw; do guion "$TMP/bin/$p" ':'; done
guion "$TMP/bin/sudo" 'echo "sudo $*" >>"$TMP/log"'
guion "$TMP/bin/git" 'echo "git $*" >>"$TMP/log"
case "$*" in *clone*tpm*) mkdir -p "${*: -1}/bin"; printf "#!/bin/sh\ncd \$HOME/.tmux/plugins; for p in \$(grep -o \"@plugin .*\" ../../.tmux.conf | cut -d/ -f2 | tr -dc \"a-z0-9.#\\\\n-\" | cut -d\"#\" -f1); do mkdir -p \$p; done; echo plugins >>\$TMP/log\n" >"${*: -1}/bin/install_plugins"; chmod +x "${*: -1}/bin/install_plugins" ;; esac'
guion "$TMP/bin/curl" 'echo "curl $*" >>"$TMP/log"; while [ $# -gt 0 ]; do [ "$1" != -o ] || echo "${BINARIO:-malo}" >"$2"; shift; done'
guion "$TMP/bin/sha256sum" 'grep -q bueno "$(sed "s/^[a-f0-9]*  //")"'
guion "$TMP/bin/systemctl" 'echo "systemctl $*" >>"$TMP/log"'
printf 'ID=fedora\n' >"$TMP/fedora"; printf 'ID=cachyos\nID_LIKE=arch\n' >"$TMP/arch"
correr() { env -i TMP="$TMP" HOME="$H" PATH="$TMP/bin:/usr/bin:/bin" BINARIO="${BINARIO:-bueno}" OS_RELEASE="${OS:-$TMP/fedora}" SESIONES="$TMP/sesiones" bash "$R/install.sh" "$@" 2>&1; }
foto() { (cd "$H" && find . | sort | xargs -d '\n' ls -ld --time-style=+ | sha1sum); }

es sin_maquina 2 "$(correr >/dev/null; echo $?)"
es maquina_desconocida "2 1" "$(o=$(correr --maquina tostadora); echo "$? $(grep -c 'externo laptop trabajo' <<<"$o")")"
es maquina_rara 2 "$(correr --maquina ../../etc/x >/dev/null; echo $?)"
es distro_equivocada "1 1" "$(o=$(OS="$TMP/arch" correr --maquina laptop); echo "$? $(grep -c fedora <<<"$o")")"

echo mia >"$H/.tmux.conf"; mkdir -p "$H/.config/systemd/user" "$H/.config/hypr-shell"; echo vieja >"$H/.config/systemd/user/mochila-mode.service"
ln -s "$R/home/.config/hypr-shell/lite-local.lua" "$H/.config/hypr-shell/lite-local.lua"
antes=$(foto); : >"$TMP/log"
es simular_no_escribe "0 si 0" "$(o=$(correr --maquina laptop --simular); echo "$? $([ "$antes" = "$(foto)" ] && echo si) $(grep -cvE '^git ' "$TMP/log")")"
es revisar_no_escribe "1 si" "$(correr --maquina laptop --revisar >/dev/null; echo "$? $([ "$antes" = "$(foto)" ] && echo si)")"

: >"$TMP/log"; correr --maquina laptop >"$TMP/salida"; es instala 0 $?
es perfil_del_equipo 1 "$(grep -c '^instalar lite$' "$TMP/log")"
es enlaza_equipo "$R/maquinas/laptop.lua" "$(readlink "$H/.config/hypr-shell/maquina.lua")"
es enlaza_lo_demas "$R/home/.tmux.conf $R/hypr/bin/tmux-agent $R/hypr/bin/mochila-mode $R/wallpapers/nocturno" "$(readlink "$H/.tmux.conf" "$H/.local/bin/tmux-agent" "$H/.local/bin/mochila-mode" "$H/Wallpapers/nocturno" | xargs)"
es respalda_lo_que_habia "mia vieja" "$(cat "$H"/.local/state/dotfiles/*/.tmux.conf "$H"/.local/state/dotfiles/*/.config/systemd/user/mochila-mode.service | xargs)"
es quita_lo_que_ya_no_se_usa "no no" "$([ -L "$H/.config/hypr-shell/lite-local.lua" ] && echo si || echo no) $([ -e "$H/.config/systemd/user/mochila-mode.service" ] && echo si || echo no)"
es instala_lo_demas "1 1 1" "$(grep -c m3shapes "$TMP/log") $(grep -c plugins "$TMP/log" | sed 's/[2-9]/1/') $([ -x "$H/.local/bin/hyprghost" ] && echo 1)"
es migra_el_tema 1 "$(grep -c 'mochila migrar' "$TMP/log")"

antes=$(foto); : >"$TMP/log"; correr --maquina laptop >/dev/null; es repetir_no_cambia "0 si 0" "$? $([ "$antes" = "$(foto)" ] && echo si) $(grep -cE '^(sudo|curl|instalar|m3)' "$TMP/log")"
es revisar_todo_bien 0 "$(correr --maquina laptop --revisar >/dev/null; echo $?)"
es revisar_recuerda_el_equipo 0 "$(correr --revisar >/dev/null; echo $?)"
rm "$H/Wallpapers/diurno"; es revisar_dice_que_falta "1 1" "$(o=$(correr --revisar); echo "$? $(grep -c 'falta.*[Ff]ondos' <<<"$o")")"

rm "$H/.local/bin/hyprghost"; BINARIO=malo correr --maquina laptop >/dev/null; es binario_alterado_no_se_instala "1 no" "$? $([ -e "$H/.local/bin/hyprghost" ] && echo si || echo no)"
BINARIO=bueno
OS="$TMP/arch" correr --maquina externo >/dev/null; es cambiar_de_equipo "$R/maquinas/externo.lua 1" "$(readlink "$H/.config/hypr-shell/maquina.lua") $(ls -d "$H"/.local/state/dotfiles/* | wc -l)"
: >"$TMP/log"; rm -f "$TMP"/sesiones/*; correr --maquina laptop --perfil lab >/dev/null; es perfil_a_mano 1 "$(grep -c '^instalar lab$' "$TMP/log")"
exit $fails
