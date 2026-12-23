#!/usr/bin/env bash
# Pruebas de escritorio-agente con un Hyprland oculto de verdad. Requiere estar en Hyprland.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
EA="$ROOT/home/.local/bin/escritorio-agente"
export ESCRITORIO_AGENTE=prueba-$$
TMP=$(mktemp -d)
trap '"$EA" cerrar >/dev/null 2>&1; rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
espera() { for _ in $(seq 40); do eval "$1" && return 0; sleep .1; done; return 1; }

"$EA" clic 1 1 2>"$TMP/err"; rc=$?
es sin_abrir_avisa "1 1" "$rc $(grep -c 'escritorio-agente abrir' "$TMP/err")"
[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || { echo "se salta el resto: no hay Hyprland"; exit $fails; }

# el usuario puede cambiar de ventana durante la prueba: solo importa que no sea la oculta
foco() { hyprctl activewindow -j | jq -r 'if .class == "aquamarine" then "robado" else "suyo" end'; }
c0=$(wl-paste -n 2>/dev/null | sha1sum)
"$EA" abrir >"$TMP/abrir" 2>&1; es abre 0 $?
# sin escritorio, "env" sale vacío y lo de abajo actuaría sobre la sesión real
[ $fails = 0 ] || { cat "$TMP/abrir"; exit $fails; }
es no_roba_el_foco suyo "$(foco)"

"$EA" captura "$TMP/a.png" >/dev/null
es captura_entera 1280x800 "$(magick identify -format %wx%h "$TMP/a.png" 2>/dev/null)"
es captura_region 300x200 "$(magick identify -format %wx%h "$("$EA" captura "$TMP/b.png" 10,20 300x200)" 2>/dev/null)"

# ratón: clic en la segunda fila de un rofi con filas de alto conocido
T='* { font: "Rubik 12"; } window { location: north west; anchor: north west; width: 400px; padding: 0; border: 0; } mainbox { children: [ listview ]; } listview { lines: 3; spacing: 0; padding: 0; border: 0; fixed-height: true; } element { padding: 15px; }'
printf 'configuration {\n me-select-entry: "";\n me-accept-entry: "MousePrimary";\n}\n' >"$TMP/t.rasi"; echo "$T" >>"$TMP/t.rasi"
capa() { (eval "$("$EA" env)"; hyprctl layers) | grep -q rofi; }
printf 'uno\ndos\ntres\n' >"$TMP/filas"
"$EA" ejecutar sh -c "rofi -dmenu -theme $TMP/t.rasi <$TMP/filas >$TMP/elegida"
espera capa; sleep .5; "$EA" clic 100 75; espera '[ -s "$TMP/elegida" ]'
es clic_elige dos "$(cat "$TMP/elegida")"

"$EA" ejecutar sh -c "rofi -dmenu <$TMP/filas >$TMP/escrito"
espera capa; sleep .5; "$EA" escribir 'ñandú & té'; "$EA" tecla ctrl+Return; espera '[ -s "$TMP/escrito" ]'
es escribe_y_teclas 'ñandú & té' "$(cat "$TMP/escrito")"

"$EA" ejecutar kitty --title hola sleep 60; espera '"$EA" ventanas | grep -q hola'
es ventanas 1 "$("$EA" ventanas | grep -c 'kitty.*hola')"
"$EA" ejecutar no-existe-xyz 2>"$TMP/err"; es programa_inexistente "1 1" "$? $(grep -c "^escritorio-agente: no existe no-existe-xyz" "$TMP/err")"
(e=$("$EA" env) && eval "$e" && echo secreto | wl-copy)
es portapapeles_aparte "$c0" "$(wl-paste -n 2>/dev/null | sha1sum)"
es foco_intacto suyo "$(foco)"

pid=$(eval "$("$EA" env)"; echo "$ESCRITORIO_AGENTE_PID")
"$EA" cerrar; es cierra "0 no" "$? $(kill -0 "$pid" 2>/dev/null && echo si || echo no)"
es cierra_sin_restos no "$([ -e "$XDG_RUNTIME_DIR/escritorio-agente/$ESCRITORIO_AGENTE" ] && echo si || echo no)"
exit $fails
