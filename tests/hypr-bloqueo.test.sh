#!/usr/bin/env bash
# Pruebas de las notificaciones y el bloqueo del lab. No bloquea la pantalla: hyprlock es falso.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
export TMP
unset HYPR_PERFIL # sin perfil no se usa Quickshell: nunca el bloqueo real
trap 'rm -rf "$TMP"' EXIT
exec </dev/null

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
mkdir -p "$TMP/bin" "$TMP/home"
CACHE="$TMP/home/.cache/hypr-shell"
IDLE="$ROOT/hypr/shell/hypridle.conf"

for c in config bloqueo; do HOME="$TMP/home" matugen color hex '#7173ac' --config "$ROOT/hypr/shell/matugen/$c.toml" --type scheme-tonal-spot --mode dark >/dev/null 2>&1; done
for f in mako.conf hyprlock.conf; do
  es "$f:sin_marcas" "si 0" "$([ -s "$CACHE/$f" ] && echo si) $(grep -c '{{' "$CACHE/$f" 2>/dev/null)"
done
# en hyprlang "#" empieza un comentario y cortaría el texto; "##" es un # literal
es hyprlock_sin_comentarios_a_medias 0 "$(sed 's/^ *#.*//; s/##//g' "$CACHE/hyprlock.conf" 2>/dev/null | grep -c '"#\|=.*[^ ]#')"
es criticas_no_caducan 1 "$(sed -n '/^\[urgency=critical\]/,$p' "$CACHE/mako.conf" 2>/dev/null | grep -c '^default-timeout=0$')"
es historial 1 "$(grep -c '^max-history=50$' "$CACHE/mako.conf" 2>/dev/null)"

es hyprlock_muestra_el_estado 1 "$(grep -c 'cmd\[update:5000\] .*/bloqueo-info.sh' "$CACHE/hyprlock.conf" 2>/dev/null)"
es iconos_del_estado "Google Sans Flex, CaskaydiaCove Nerd Font Propo" "$(awk -F' = ' '/bloqueo-info.sh/{estado=1} estado && /font_family/{print $2; exit}' "$CACHE/hyprlock.conf")"
teclado() { # DISTRIBUCIÓN MAYÚS → las dos líneas
  printf '#!/bin/sh\necho '"'"'{"keyboards":[{"main":false,"capsLock":%s,"active_keymap":"x"},{"main":true,"capsLock":false,"active_keymap":"%s"}]}'"'"'\n' "$2" "$1" >"$TMP/bin/hyprctl"; chmod +x "$TMP/bin/hyprctl"
  PATH="$TMP/bin:$PATH" "$ROOT/hypr/shell/bin/teclado.sh" | paste -sd'|'
}
es teclado_dvorak "false|Dvorak latino" "$(teclado 'Spanish (Latin American, Dvorak)' false)"
es teclado_trabajo "false|Dvorak español" "$(teclado 'Spanish (Dvorak)' false)"
es teclado_latam "true|Español latino" "$(teclado 'Spanish (Latin American)' true)"
es teclado_otro "false|English (US)" "$(teclado 'English (US)' false)"
rm "$TMP/bin/hyprctl"
# --- hypridle ---
es bloquea_antes_de_suspender "1 1" "$(grep -cE '^ *before_sleep_cmd = loginctl lock-session' "$IDLE") $(grep -cE '^ *inhibit_sleep = 3' "$IDLE")"
es tiempos "300 loginctl lock-session|330 hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'" "$(awk -F' = ' '/^ *timeout/{t=$2} /^ *on-timeout/{sub(/^[^=]*= /,""); print t" "$0}' "$IDLE" | paste -sd'|')"
es no_suspende_solo 0 "$(grep -c 'systemctl suspend' "$IDLE")"

# --- bloquear.sh ---
printf '#!/bin/bash\necho "hyprlock $*" >>"$TMP/log"; echo "$FORMA" >"$TMP/forma"\n' >"$TMP/bin/hyprlock"
printf '#!/bin/bash\n[ -n "$YA" ]\n' >"$TMP/bin/pidof"
chmod +x "$TMP/bin/"*
bloquear() { : >"$TMP/log"; XDG_RUNTIME_DIR="$TMP" HOME="$TMP/$1" PATH="$TMP/bin:$PATH" "$ROOT/hypr/shell/bin/bloquear.sh"; cat "$TMP/log"; }
es bloquea_con_su_config "hyprlock --config $CACHE/hyprlock.conf" "$(bloquear home 2>&1)"
es forma_de_los_puntos 1 "$(wc -m <"$TMP/forma" | awk '{print $1 - 1}')"
es formas_sin_repetir 0 "$(for _ in {1..25}; do bloquear home >/dev/null; cat "$TMP/forma"; done | uniq -d | wc -l)"
ejemplo=/usr/share/hypr/hyprlock.conf
[ -s "$ejemplo" ] || ejemplo=/usr/share/doc/hyprlock/example.conf
es bloquea_sin_colores "hyprlock --config $ejemplo" "$(bloquear vacio 2>&1)"
es no_bloquea_dos_veces "" "$(YA=1 bloquear home 2>&1)"

# --- en el lab bloquea Quickshell y hyprlock es la red de seguridad ---
qs() { printf '#!/bin/bash\necho "quickshell ${*##*/}" >>"$TMP/log"; %s\n' "$1" >"$TMP/bin/quickshell"; chmod +x "$TMP/bin/quickshell"; }
export HYPR_PERFIL=lab
qs 'exit 42'; es lab_quickshell "quickshell bloqueo.qml" "$(bloquear home 2>&1 | sed 's/-p //')"
qs 'exit 0'; es lab_salir_sin_desbloquear_usa_hyprlock "quickshell hyprlock" "$(bloquear home 2>&1 | cut -d' ' -f1 | xargs)"
qs 'exit 255'; es lab_no_carga_usa_hyprlock "quickshell hyprlock" "$(bloquear home 2>&1 | cut -d' ' -f1 | xargs)"
qs 'kill -SEGV $$'; es lab_caida_usa_hyprlock "quickshell hyprlock" "$(bloquear home 2>/dev/null | cut -d' ' -f1 | xargs)"
qs 'sleep 1; exit 42'; bloquear home >/dev/null 2>&1 & sleep .4
XDG_RUNTIME_DIR="$TMP" HOME="$TMP/home" PATH="$TMP/bin:$PATH" "$ROOT/hypr/shell/bin/bloquear.sh"; wait
es lab_no_bloquea_dos_veces 1 "$(grep -c . "$TMP/log")"
rm "$TMP/bin/quickshell"; es lab_sin_quickshell "hyprlock" "$(QUICKSHELL=no-existe bloquear home 2>&1 | cut -d' ' -f1)"
export HYPR_PERFIL=lite; qs 'exit 42'; es lite_quickshell_si_lo_hay "quickshell" "$(bloquear home 2>&1 | cut -d' ' -f1)"

exit $fails
