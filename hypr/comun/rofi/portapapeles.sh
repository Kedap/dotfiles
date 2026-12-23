#!/usr/bin/env bash
# Historial de cliphist: Enter pega en la ventana con foco, Alt+D borra la entrada.
# Las imágenes se ven en miniatura; la seleccionada, en grande.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores

# En memoria: lo copiado no queda en el disco y desaparece al cerrar la sesión
export MINIATURAS="${XDG_RUNTIME_DIR:-/tmp}/hypr-portapapeles"
mkdir -p "$MINIATURAS"
chmod 700 "$MINIATURAS"
lista=$(mktemp)
trap 'rm -f "$lista"' EXIT

# "ID<TAB>[[ binary data 212 KiB png 1920x1080 ]]" → "ID-212-KiB-png-1920x1080"
imagenes() { sed -n 's/^\([0-9]*\)\t\[\[ binary data \([^ ]*\) \([^ ]*\) \([a-z]*\) \([0-9x]*\) \]\]$/\1-\2-\3-\4-\5/p' "$lista"; }

# Saca las imágenes que falten y borra las que ya no están en el historial
miniaturas() {
  comm -13 <(ls "$MINIATURAS" | sort) <(imagenes | sort) | xargs -r -P8 -I{} bash -c '
    f=$1; t=$(mktemp "$MINIATURAS/.XXXXXX")
    if printf "%s\t" "${f%%-*}" | cliphist decode >"$t"; then mv "$t" "$MINIATURAS/$f"; else rm -f "$t"; fi' _ {}
  comm -23 <(ls "$MINIATURAS" | sort) <(imagenes | sort) | (cd "$MINIATURAS" && xargs -r -d '\n' rm -f --)
}

# rofi no parte las líneas largas: van partidas para la vista. La lista solo enseña la
# primera, y se busca en el texto entero (meta).
filas() {
  awk -F'\t' -v dir="$MINIATURAS" '
  function partir(s,    linea, corte, n, todo) {
    while (length(s) > 32 && ++n < 16) {
      linea = substr(s, 1, 33)
      corte = match(linea, / [^ ]*$/)
      if (corte < 12) { corte = 33; linea = substr(s, 1, 32); s = substr(s, 33) }
      else { linea = substr(s, 1, corte - 1); s = substr(s, corte + 1) }
      todo = todo linea "\n"
    }
    return todo (length(s) > 32 ? substr(s, 1, 31) "…" : s)
  }
  {
    id = $1; sub(/^[^\t]*\t/, ""); gsub(/[\x1e\x1f]/, " ")
    if (split($0, d, " ") == 8 && $0 ~ /^\[\[ binary data .* \]\]$/)
      printf "Imagen · %s · %s %s · %s%cicon\x1f%s/%s-%s-%s-%s-%s\x1e", d[7], d[4], d[5], d[6], 0, dir, id, d[4], d[5], d[6], d[7]
    else printf "%s%cmeta\x1f%s\x1e", partir($0), 0, $0
  }' "$lista"
}

while :; do
  cliphist -preview-width 600 list >"$lista" # la vista enseña el texto elegido
  miniaturas
  rc=0
  i=$(filas | elegir portapapeles -p Portapapeles -show-icons -sep '\x1e' -eh 1 -kb-custom-1 Alt+d \
    -mesg '<b>Enter</b> pegar · <b>Alt+D</b> borrar') || rc=$?
  case $rc in
    0) break ;;
    10) sed -n "$((i + 1))p" "$lista" | cliphist delete ;;
    *) exit $rc ;;
  esac
done

entrada=$(sed -n "$((i + 1))p" "$lista")
printf '%s\n' "$entrada" | cliphist decode | wl-copy
sleep 0.15 # que el foco vuelva a la ventana
# En las terminales Ctrl+V es otra cosa, salvo para imágenes: es la tecla con la
# que Claude Code y otros programas de terminal las reciben.
case $(hyprctl activewindow -j | jq -r '.class // ""'):$entrada in
  *$'\t[[ binary data '*) wtype -M ctrl v ;;
  kitty:* | foot:* | Alacritty:* | com.mitchellh.ghostty:*) wtype -M ctrl -M shift v ;;
  *) wtype -M ctrl v ;;
esac
