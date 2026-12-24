#!/usr/bin/env bash
# Pruebas de hypr/comun/rofi/menu.sh: un clic en el riel (códigos 20-25) cambia de modo.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
MENU="$ROOT/hypr/comun/rofi/menu.sh"
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}

mkdir -p "$TMP/bin" "$TMP/home/.local/state/caelestia" "$TMP/home/Documentos/repos/a/.git"
cp "$ROOT/tests/fixtures/caelestia-scheme.json" "$TMP/home/.local/state/caelestia/scheme.json"
# rofi falso: cada apertura toma la siguiente línea "código salida" de guion y anota su tema
cat >"$TMP/bin/rofi" <<'F'
#!/bin/bash
cat >/dev/null
while [ $# -gt 0 ]; do [ "$1" = -theme ] && basename "$2" .rasi >>"$TMP/abiertos"; shift; done
read -r rc salida <"$TMP/guion"; sed -i 1d "$TMP/guion"
[ -n "$salida" ] && echo "$salida"
exit "$rc"
F
printf '#!/bin/sh\nexit 0\n' | tee "$TMP/bin/rbw" "$TMP/bin/kitty" >/dev/null
printf '#!/bin/sh\necho "$*" >>"$TMP/avisos"\n' >"$TMP/bin/notify-send"
printf '#!/bin/sh\n[ "$3" != list ] || printf "1\\tuno\\n"\n' >"$TMP/bin/cliphist"
# rofi-rbw falso: llama a rofi (el de filas/) con su tema, como el real
cat >"$TMP/bin/rofi-rbw" <<'F'
#!/bin/bash
while [ $# -gt 1 ]; do [ "$1" = --selector-args ] && eval "a=($2)"; shift; done
echo '<b>x</b>  u' | rofi -dmenu "${a[@]}" >"$TMP/rbw.salida"; echo $? >"$TMP/rbw.rc"
exit 0
F
chmod +x "$TMP/bin/"*
correr() { # modo, luego un "código salida" por apertura
  local modo=$1; shift; rm -f "$TMP"/{abiertos,rbw.rc,rbw.salida}; printf '%s\n' "$@" >"$TMP/guion"
  HOME="$TMP/home" PATH="$TMP/bin:$PATH" XDG_RUNTIME_DIR="$TMP" HYPR_ESQUEMA="$ESQ" timeout 10 "$MENU" "$modo" 2>"$TMP/err"
}
abiertos() { tr '\n' ' ' <"$TMP/abiertos" 2>/dev/null; }

# un fallo de rofi (65) no se queda callado; cancelar (1) sí
correr proyectos "65"; es error_de_rofi_avisa 1 "$(grep -c 'proyectos.*65' "$TMP/avisos" 2>/dev/null)"
rm -f "$TMP/avisos"; correr proyectos "1"; es cancelar_no_avisa no "$([ -e "$TMP/avisos" ] && echo si || echo no)"
correr proyectos "24" "1"
es clic_cambia_de_modo "proyectos bitwarden " "$(abiertos)"
correr bitwarden "21" "1"
es riel_en_bitwarden "bitwarden proyectos " "$(abiertos)"
es rbw_ve_una_cancelacion 1 "$(cat "$TMP/rbw.rc")"
# el riel también responde cuando la búsqueda no tiene resultados
correr proyectos "24 -1" "21 -1" "1"
es riel_sin_resultados "proyectos bitwarden proyectos " "$(abiertos)"
# Ctrl+Tab (26) y Ctrl+Shift+Tab (27) recorren el riel, también por los extremos
correr portapapeles "26" "27" "27" "1"
es ctrl_tab_recorre_el_riel "portapapeles apps portapapeles bitwarden " "$(abiertos)"
correr sesion "26" "1"
es ctrl_tab_fuera_del_riel "sesion apps " "$(abiertos)"
es ctrl_numero_en_el_orden_del_riel "1 2 3 4 5 6" "$(sed -nE 's/^ *kb-custom-1[1-6]: "Control\+([1-6])";.*/\1/p' "$ROOT/hypr/comun/rofi/base.rasi" | xargs)"
correr proyectos "1"
es escape_termina "proyectos " "$(abiertos)"
correr proyectos "0 -1"
es enter_sin_resultados_termina "proyectos " "$(abiertos)"
correr nada; rc=$?
es modo_desconocido "2 si" "$rc $([ -s "$TMP/err" ] && echo si)"

# WhatsApp: alias, luego chats recientes; el nombre elegido llega por stdin al buscador
mkdir -p "$TMP/repo/hypr/shell/bin" "$TMP/home/.config/hypr-shell" "$TMP/home/.local/state/hypr-rofi"
cp -r "$ROOT/hypr/comun" "$TMP/repo/hypr/"
printf '#!/bin/sh\n[ "$1" = --recordar ] || cat >"$TMP/chat"\n' >"$TMP/repo/hypr/shell/bin/chat-whatsapp.py"
chmod +x "$TMP/repo/hypr/shell/bin/chat-whatsapp.py"
sed 's/^cat >.*/cat >"$TMP\/filas"/' "$TMP/bin/rofi" >"$TMP/rofi2"
whatsapp() { # "código salida" → lo que recibe el buscador, entre corchetes
  rm -f "$TMP/chat"; cp "$TMP/bin/rofi" "$TMP/rofi1"; cat "$TMP/rofi2" >"$TMP/bin/rofi"
  MENU="$TMP/repo/hypr/comun/rofi/menu.sh" correr whatsapp "$@"
  cat "$TMP/rofi1" >"$TMP/bin/rofi"
  [ -e "$TMP/chat" ] && echo "[$(cat "$TMP/chat")]" || echo nada
}
es whatsapp_sin_lista "[Ana]" "$(whatsapp "0 -1 Ana")"
printf 'Ana & <Eva>\nMaría López\n' >"$TMP/home/.local/state/hypr-rofi/chats"
es whatsapp_sin_archivo_de_alias "[María López]" "$(whatsapp "0 1 ")"
printf '# mis alias\nmamá = María López\nroto\n  tía=Eva = Sol \n' >"$TMP/home/.config/hypr-shell/alias-whatsapp"
es whatsapp_alias "[María López]" "$(whatsapp "0 0 ma")"
es whatsapp_filas "mamá · María López|tía · Eva = Sol|Ana & <Eva>" "$(paste -sd'|' "$TMP/filas")"
es whatsapp_chat "[Ana & <Eva>]" "$(whatsapp "0 2 ")"
es whatsapp_fuera_de_la_lista "[Luis P]" "$(whatsapp "0 -1 Luis P")"
es whatsapp_escape nada "$(whatsapp "1")"
# Alt+A (10) pide el apodo del chat señalado: lo pone, lo cambia o, vacío, lo quita
alias_wa() { paste -sd'|' "$TMP/home/.config/hypr-shell/alias-whatsapp"; }
rm "$TMP/home/.config/hypr-shell/alias-whatsapp"
es apodo_pone "nada Eva = Ana & <Eva>" "$(whatsapp "10 0 " "0  Eva " "1") $(alias_wa)"
whatsapp "10 1 " "0 =# ma = má" "1" >/dev/null
es apodo_limpio "Eva = Ana & <Eva>|ma má = María López" "$(alias_wa)"
whatsapp "10 0 " "0 tía" "1" >/dev/null
es apodo_cambia "ma má = María López|tía = Ana & <Eva>" "$(alias_wa)"
whatsapp "10 0 " "0 tía" "1" >/dev/null
es apodo_no_se_repite "tía = María López" "$(alias_wa)"
whatsapp "10 0 " "1" "1" >/dev/null
es apodo_cancelar "tía = María López" "$(alias_wa)"
whatsapp "10 0 " "0" "1" >/dev/null
es apodo_quita "" "$(alias_wa)"
es apodo_abre_despues "[María López]" "$(whatsapp "10 1 " "0 mari" "0 0 ")"

es whatsapp_cambia_de_modo "nada whatsapp proyectos " "$(whatsapp "21 -1 x" "1") $(abiertos)"

# rofi usa los colores del perfil actual aunque los guardados sean más recientes
C="$TMP/home/.cache/hypr-rofi/colores.rasi"
sed 's/bfc1ff/112233/' "$ROOT/tests/fixtures/caelestia-scheme.json" >"$TMP/lab.json"
touch -d '-1 hour' "$TMP/lab.json"
ESQ="$TMP/lab.json" correr proyectos "1"
es colores_del_lab '#112233;' "$(awk '$1=="primary:"{print $2}' "$C")"
correr proyectos "1"
es colores_de_caelestia '#bfc1ff;' "$(awk '$1=="primary:"{print $2}' "$C")"

# caelestia abre los modos por menu.sh: directos, el riel no haría nada
es caelestia_usa_menu "1 2 0" "$(grep -c 'rofi/menu.sh bitwarden' "$ROOT/hypr/caelestia/hypr-user.lua") $(grep -cE 'rofi/menu.sh.*(bitwarden|proyectos)' "$ROOT/hypr/caelestia/shell.json") $(cat "$ROOT"/hypr/caelestia/{hypr-user.lua,shell.json} | grep -cE '(bitwarden|proyectos)\.sh')"

exit $fails
