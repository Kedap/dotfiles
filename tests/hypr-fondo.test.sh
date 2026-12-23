#!/usr/bin/env bash
# Pruebas del fondo, los colores y el arranque del lab (matugen real; lo demás, simulado).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
unset HYPR_PERFIL
export TMP DOTFILES=$ROOT HYPRLAND_INSTANCE_SIGNATURE=prueba
trap 'rm -rf "$TMP"' EXIT

exec </dev/null
fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
mkdir -p "$TMP"/{bin,home,run/hypr/prueba,fotos/diurno,fotos/nocturno}
LOCK="$TMP/run/hypr/prueba/hyprland.lock" # su primera línea es el PID de Hyprland
CACHE="$TMP/home/.cache/hypr-shell"
for p in caelestia hyprctl makoctl pkill swaybg waybar mako hypridle gammastep mpris-proxy wl-paste gnome-keyring-daemon notify-send fondo quickshell; do
  printf '#!/bin/bash\necho "%s $*" >>"$TMP/log"\n' $p >"$TMP/bin/$p"
done
printf '#!/bin/bash\n[ "$1" = +%%H ] && echo "$HORA" || exec /usr/bin/date "$@"\n' >"$TMP/bin/date"
# al segundo sueño la sesión ya terminó
printf '#!/bin/bash\n[ "$1" = 2 ] || rm -f "%s"\n/usr/bin/sleep .2\n' "$LOCK" >"$TMP/bin/sleep"
printf '#!/bin/bash\n[ -n "$MAKO" ]\n' >"$TMP/bin/pgrep"
chmod +x "$TMP/bin/"*
con() { HOME="$TMP/home" XDG_RUNTIME_DIR="$TMP/run" PATH="$TMP/bin:$PATH" timeout 20 "$@"; }
sesion() { printf '%s\nwayland-1\n' "$1" >"$LOCK"; }

# --- ciclo ---
: >"$TMP/log"; sesion $$
HORA=12 con timeout 5 fish "$ROOT/hypr/comun/wallpaper.fish" /w 10800; rc=$?
es ciclo_termina_con_su_sesion 0 $rc
es caelestia_por_defecto 'caelestia wallpaper -r /w/diurno' "$(cat "$TMP/log")"
: >"$TMP/log"; sesion $$
HORA=22 con fish "$ROOT/hypr/comun/wallpaper.fish" /w 10800 fondo x
es ciclo_otro_comando 'fondo x /w/nocturno' "$(cat "$TMP/log")"
sleep 0 & muerto=$!; wait $muerto
: >"$TMP/log"; sesion $muerto
HORA=22 con timeout 5 fish "$ROOT/hypr/comun/wallpaper.fish" /w 10800 fondo x
es ciclo_no_sobrevive_a_un_cierre_brusco "" "$(cat "$TMP/log")"
rm "$TMP/bin/sleep"

# --- fondo y colores ---
magick -size 200x120 gradient:'#aa3344'-'#221111' "$TMP/fotos/diurno/a b.png"
: >"$TMP/log"
MAKO=1 con "$ROOT/hypr/shell/bin/fondo.sh" "$TMP/fotos/diurno" >/dev/null 2>"$TMP/err"; rc=$?
es fondo_ok 0 $rc
es esquema_valido 0 "$(con "$ROOT/hypr/comun/rofi/colores.sh" "$CACHE/esquema.json" "$TMP/c.rasi" 2>&1; echo $?)"
es colores_lua "string 6" "$(lua -e "local c = dofile('$CACHE/colores.lua') print(type(c.primary), #c.primary)" 2>&1 | tr '\t' ' ')"
es sin_marcas_por_resolver "" "$(grep -l '{{' "$CACHE"/*.* 2>/dev/null)"
es iconos_completos "$(ls "$ROOT/hypr/shell/waybar/iconos")" "$(ls "$CACHE/iconos" 2>&1)"
coral() { grep -o 'fill="#[0-9a-f]*"' "$CACHE/iconos/fantasma-1.svg" | head -1; }
rojo=$(coral)
es fondo_actual "$TMP/fotos/diurno/a b.png" "$(readlink "$CACHE/fondo")"
es fondo_en_pantalla 1 "$(grep -c "^swaybg .*a b.png" "$TMP/log")"
es fondo_avisa_a_todos 3 "$(grep -c -e '^hyprctl reload' -e '^makoctl reload' -e '^pkill .*USR2.*waybar' "$TMP/log")"

antes=$(cat "$CACHE/esquema.json" | sha1sum); echo no soy una imagen >"$TMP/fotos/mala.png"
con "$ROOT/hypr/shell/bin/fondo.sh" "$TMP/fotos/mala.png" >/dev/null 2>&1; rc=$?
es imagen_rota "1 $antes $TMP/fotos/diurno/a b.png" "$rc $(cat "$CACHE/esquema.json" | sha1sum) $(readlink "$CACHE/fondo")"
con "$ROOT/hypr/shell/bin/fondo.sh" "$TMP/fotos/nocturno" >/dev/null 2>&1; es carpeta_vacia 1 $?
: >"$TMP/log"; con "$ROOT/hypr/shell/bin/fondo.sh" '#33aa55' >/dev/null 2>&1; rc=$?
es solo_color "0 0 si" "$rc $(grep -c ^swaybg "$TMP/log") $([ "$antes" != "$(cat "$CACHE/esquema.json" | sha1sum)" ] && echo si)"
logo() { HYPR_PERFIL=$1 con "$ROOT/hypr/shell/bin/fondo.sh" '#33aa55' >/dev/null 2>&1; cmp -s "$CACHE/iconos/logo.svg" "$CACHE/iconos/cerezas.svg" && echo cerezas || echo fantasma; }
es logo_por_perfil "cerezas fantasma" "$(logo lite) $(logo lab)"
es iconos_siguen_al_fondo si "$([ -n "$rojo" ] && [ "$rojo" != "$(coral)" ] && echo si)"
# makoctl sin mako se cuelga, o D-Bus arranca mako con la configuración por defecto
es sin_mako_no_lo_llama 0 "$(grep -c ^makoctl "$TMP/log")"

printf '#!/bin/bash\n/usr/bin/sleep 15\n' >"$TMP/bin/makoctl"
t=$SECONDS; MAKO=1 con "$ROOT/hypr/shell/bin/fondo.sh" '#33aa55' >/dev/null 2>&1
es mako_colgado_no_bloquea "0 si" "$? $([ $((SECONDS - t)) -lt 6 ] && echo si)"

# --- fondo del bloqueo ---
fondo() { con "$ROOT/hypr/shell/bin/fondo.sh" "$@" >/dev/null 2>&1; }
pantallas() { echo "$(basename "$(readlink "$CACHE/fondo")") $(basename "$(readlink "$CACHE/fondo-bloqueo")")"; }
suma() { sha1sum <"$CACHE/$1"; }
mkdir -p "$TMP/fotos/dos"; magick -size 60x40 xc:'#3355cc' "$TMP/fotos/dos/azul.png"; magick -size 60x40 xc:'#cc5533' "$TMP/fotos/dos/rojo.png"
es bloqueo_distinto_al_escritorio 0 "$(for _ in 1 2 3 4; do fondo "$TMP/fotos/dos"; pantallas; done | grep -vcE '^(azul.png rojo.png|rojo.png azul.png)$')"
es bloqueo_con_sus_colores si "$([ "$(suma esquema.json)" != "$(suma esquema-bloqueo.json)" ] && echo si)"
fondo "$TMP/fotos/diurno"; es bloqueo_carpeta_de_una "a b.png a b.png" "$(pantallas)"
fondo "$TMP/fotos/dos/azul.png"; es imagen_suelta_no_toca_el_bloqueo "azul.png a b.png" "$(pantallas)"
antes=$(suma esquema.json); : >"$TMP/log"; fondo --bloqueo "$TMP/fotos/dos/rojo.png"
es solo_el_bloqueo "azul.png rojo.png $antes 0" "$(pantallas) $(suma esquema.json) $(grep -c ^swaybg "$TMP/log")"
fondo --bloqueo "$TMP/fotos/mala.png"; es bloqueo_imagen_rota "1 azul.png rojo.png" "$? $(pantallas)"

# --- avatar del bloqueo ---
es sin_foto_no_hay_avatar "no" "$([ -e "$CACHE/avatar.png" ] && echo si || echo no)"
magick -size 90x60 gradient:red-blue -bordercolor black -border 20 "png:$TMP/home/.face"
con "$ROOT/hypr/shell/bin/fondo.sh" '#33aa55' >/dev/null 2>&1; rc=$?
es avatar_recortado "0 320x320 0 1" "$rc $(magick "$CACHE/avatar.png" -format '%wx%h %[fx:p{0,0}.a] %[fx:p{160,160}.a]' info: 2>&1)"
es avatar_sin_marco 1 "$(magick "$CACHE/avatar.png" -format '%[fx:p{160,12}.r>0.8]' info: 2>&1)"
rm "$CACHE/avatar.png"; echo no soy una imagen >"$TMP/home/.face"
con "$ROOT/hypr/shell/bin/fondo.sh" '#33aa55' >/dev/null 2>&1; es foto_rota_no_estorba "0 no" "$? $([ -e "$CACHE/avatar.png" ] && echo si || echo no)"
rm "$TMP/home/.face"

# --- arranque ---
printf '#!/bin/bash\necho "$2" >>"$TMP/fondos"\n' >"$TMP/bin/fish"
chmod +x "$TMP/bin/fish"
: >"$TMP/log"; con "$ROOT/hypr/shell/bin/arranque.sh" >/dev/null 2>&1; rc=$?; sleep .5
es fondos_del_repo "$ROOT/wallpapers" "$(cat "$TMP/fondos")"
mkdir "$TMP/home/Wallpapers"
es arranque "0 waybar mako hypridle gammastep mpris-proxy wl-paste gnome-keyring-daemon" "$rc $(for p in waybar mako hypridle gammastep mpris-proxy wl-paste gnome-keyring-daemon; do grep -q "^$p " "$TMP/log" && printf '%s ' $p; done | sed 's/ $//')"
: >"$TMP/log"; HYPR_SIN_SERVICIOS=1 con "$ROOT/hypr/shell/bin/arranque.sh" >/dev/null 2>&1; sleep .5
es fondos_del_usuario "$TMP/home/Wallpapers" "$(tail -1 "$TMP/fondos")"
es sin_servicios "2 0" "$(grep -c -e '^waybar ' -e '^mako ' "$TMP/log") $(grep -c -e '^hypridle' -e '^wl-paste' -e '^gnome-keyring' -e '^gammastep' "$TMP/log")"
arrancado() { : >"$TMP/log"; HYPR_PERFIL=$1 HYPR_SIN_SERVICIOS=1 con "$ROOT/hypr/shell/bin/arranque.sh" >/dev/null 2>&1; sleep .5; sed -nE 's|^(mako) .*|\1|p; s|^(quickshell) -p .*/(isla)\.qml$|\2|p; s|^waybar -c .*/(config[^ ]*) .*|\1|p' "$TMP/log" | sort | xargs; }
es lab_con_isla "config-isla.jsonc isla" "$(arrancado lab)"
es lite_con_mako "config.jsonc mako" "$(arrancado lite)"
isla() { con "$ROOT/hypr/shell/bin/isla.sh" "$@" >/dev/null 2>"$TMP/err"; local rc=$?; sleep .4; return $rc; }
HYPR_PERFIL=lite isla si; es lite_con_isla_si_la_pides "config-isla.jsonc isla" "$(arrancado lite)"
HYPR_PERFIL=lab isla no; es lab_sin_isla_si_la_quitas "config.jsonc mako" "$(arrancado lab)"
isla quizas; es isla_opcion_rara "2 no" "$? $(cat "$TMP/home/.config/hypr-shell/isla")"
(unset HYPRLAND_INSTANCE_SIGNATURE; isla si); es isla_fuera_de_hyprland "1 no" "$? $(cat "$TMP/home/.config/hypr-shell/isla")"
rm "$TMP/home/.config/hypr-shell/isla"
antes=$(readlink "$CACHE/fondo"); fondo --help; es lo_que_no_existe_no_es_un_fondo "1 $antes" "$? $(readlink "$CACHE/fondo")"
es lab_sin_quickshell_usa_mako "config.jsonc mako" "$(QUICKSHELL=no-existe arrancado lab)"
rm -f "$CACHE/mako.conf"; con "$ROOT/hypr/shell/bin/arranque.sh" >/dev/null 2>&1
es regenera_lo_que_falte si "$([ -s "$CACHE/mako.conf" ] && echo si)"
mkdir "$TMP/pocos"; for p in bash env sh cat dirname readlink mkdir sleep fish date; do ln -s "$(command -v $p)" "$TMP/pocos/$p"; done
HOME="$TMP/vacio" XDG_RUNTIME_DIR="$TMP/run" timeout 20 env PATH="$TMP/pocos" "$ROOT/hypr/shell/bin/arranque.sh" >/dev/null 2>"$TMP/err"; rc=$?
es sin_programas "0 1 1" "$rc $(grep -c 'falta waybar' "$TMP/err") $(grep -c 'falta mako' "$TMP/err")"

exit $fails
