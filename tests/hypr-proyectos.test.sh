#!/usr/bin/env bash
# Pruebas de hypr/comun/rofi/proyectos.sh (con rofi, kitty y colores simulados).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PROYECTOS="$ROOT/hypr/comun/rofi/proyectos.sh"
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}

R="$TMP/home/Documentos/repos"
mkdir -p "$R/b.c/.git" "$R/a/.git" "$R/sin-git" "$R/con espacio/.git"

es listar $'a\nb.c\ncon espacio' "$("$PROYECTOS" --listar "$R")"
es sesion_punto b_c "$("$PROYECTOS" --nombre-sesion b.c)"
es sesion_dos_puntos x_y "$("$PROYECTOS" --nombre-sesion x:y)"

mkdir -p "$R/b_c/.git"; es sesion_sin_choques "b_c b_c_" "$(HOME="$TMP/home" "$PROYECTOS" --nombre-sesion b_c) $(HOME="$TMP/home" "$PROYECTOS" --nombre-sesion b.c)"; rmdir "$R/b_c/.git" "$R/b_c"

# Elegir una fila abre kitty en la sesión y la ruta de ESE repo.
mkdir -p "$TMP/bin"
printf '#!/bin/sh\ncat >/dev/null\n[ -n "$ELEGIR" ] || exit 1\necho "$ELEGIR"\n' >"$TMP/bin/rofi"
printf '#!/bin/sh\nprintf "%%s|" "$@" >"$TMP/kitty.log"\n' >"$TMP/bin/kitty"
chmod +x "$TMP/bin/"*
correr() { rm -f "$TMP/kitty.log"; HOME="$TMP/home" XDG_CACHE_HOME= XDG_STATE_HOME= PATH="$TMP/bin:$PATH" ELEGIR=$1 "$PROYECTOS"; }

correr 1
es abre_el_elegido "-e|tmux|new-session|-A|-s|b_c|-c|$R/b.c|" "$(cat "$TMP/kitty.log" 2>/dev/null)"
correr ""
es cancelar_no_abre_nada "" "$(cat "$TMP/kitty.log" 2>/dev/null)"

exit $fails
