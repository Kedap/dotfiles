# Funciones de los modos de rofi. Se carga con: source "$AQUI/comun.sh"
# Un modo termina con 20-27 cuando se cambia de modo desde el riel o el teclado (menu.sh).

# Regenera siempre los colores: el esquema es el del perfil en uso (caelestia o
# lab) y comparar fechas dejaría los del otro. Si falla, sirven los anteriores.
preparar_colores() {
  "$AQUI/colores.sh" "${HYPR_ESQUEMA:-$HOME/.local/state/caelestia/scheme.json}" "$HOME/.cache/hypr-rofi/colores.rasi" || true
}

# salida_de_rofi CÓDIGO ÍNDICE: imprime el índice y devuelve el código.
# rofi devuelve -1 cuando la búsqueda no tiene resultados: eso no es elegir
# nada, salvo que el código sea un clic en el riel.
salida_de_rofi() {
  if [ "$1" -lt 20 ] && [ "$2" = -1 ]; then return 1; fi
  if [ -n "$2" ]; then echo "$2"; fi
  return "$1"
}

# elegir TEMA ARGS...: filas por stdin → índice elegido
elegir() {
  local tema=$1 i rc=0
  shift
  i=$(rofi -dmenu -i -format i -theme "$AQUI/$tema.rasi" "$@") || rc=$?
  salida_de_rofi "$rc" "$i"
}

# escapar: texto por stdin → texto seguro para -markup-rows
escapar() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }
