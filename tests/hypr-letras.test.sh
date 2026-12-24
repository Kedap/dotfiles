#!/usr/bin/env bash
# Pruebas de hypr/shell/bin/letras.sh (con curl simulado: no sale a la red).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
export TMP
trap 'rm -rf "$TMP"' EXIT

fails=0
es() { # nombre esperado obtenido
  if [ "$2" = "$3" ]; then echo "ok    $1"; else
    echo "FAIL  $1"; printf '      esperado: %q\n      obtenido: %q\n' "$2" "$3"; fails=$((fails + 1)); fi
}
mkdir -p "$TMP/bin"
# Responde con $TMP/get o $TMP/search; si no existe, 404. $CODIGO fuerza otro.
cat >"$TMP/bin/curl" <<'F'
#!/bin/bash
printf '%s|' "$@" >>"$TMP/log"; echo >>"$TMP/log"
[ -z "$SIN_RED" ] || exit 6
while [ $# -gt 0 ]; do case $1 in -o) salida=$2; shift ;; https://*/get) que=get ;; https://*/search) que=search ;; esac; shift; done
if [ -n "$CODIGO" ]; then echo "$CODIGO"; elif [ -e "$TMP/$que" ]; then cp "$TMP/$que" "$salida"; echo 200; else echo 404; fi
F
chmod +x "$TMP/bin/curl"
export SIN_RED= CODIGO=
letra() { : >"$TMP/log"; XDG_CACHE_HOME="$TMP/cache" PATH="$TMP/bin:$PATH" timeout 10 "$ROOT/hypr/shell/bin/letras.sh" "$@" 2>/dev/null | tr '\t\n' '>|'; rc=${PIPESTATUS[0]}; echo "$rc" >"$TMP/rc"; }
nueva() { rm -rf "$TMP"/{cache,get,search}; }
veces() { grep -c . "$TMP/log"; }

nueva; printf '{"syncedLyrics":"[ar:x]\\n[00:12.50] Hola\\r\\n[01:02.00]\\n[00:20.00][00:05.10] Coro <00:20.50>dos","plainLyrics":"Hola"}' >"$TMP/get"
es sincronizada "5.10>Coro dos|12.50>Hola|20.00>Coro dos|62.00>|" "$(letra 'A & B' 'C/D' Disco 160.4)"
es pide_con_todo 1 "$(grep -c 'track_name=A & B|.*artist_name=C/D|.*album_name=Disco|.*duration=160|' "$TMP/log")"
es de_la_cache "5.10>Coro dos|12.50>Hola|20.00>Coro dos|62.00>| 0" "$(letra 'A & B' 'C/D' Disco 160.4) $(veces)"

# No está tal cual: se busca con el título limpio y solo vale si dura lo mismo
nueva; echo '[{"duration":300,"syncedLyrics":"[00:01.00] otra"},{"duration":161,"syncedLyrics":null,"plainLyrics":"sin tiempos"},{"duration":162,"syncedLyrics":"[00:01.00] esta"}]' >"$TMP/search"
es busca "1.00>esta|" "$(letra 'Tema (Official Video) [4K]' 'Ana - Topic' '' 160)"
es busca_limpio 1 "$(grep -c '/search|.*track_name=Tema|.*artist_name=Ana|' "$TMP/log")"
nueva; echo '[{"duration":300,"syncedLyrics":"[00:01.00] otra"}]' >"$TMP/search"
es no_inventa " 0" "$(letra Tema Ana '' 160) $(cat "$TMP/rc")"
es recuerda_que_no_hay " 0" "$(letra Tema Ana '' 160) $(veces)"

# SimpMusic no dice cuánto dura: vale la versión más común, y se cuenta su duración
nueva; echo '[{"duration":287,"syncedLyrics":"[00:01.00] radio"},{"duration":350.4,"syncedLyrics":"[00:01.00] disco"},{"duration":350,"syncedLyrics":"[00:01.00] otra"}]' >"$TMP/search"
es sin_duracion "=>350|1.00>disco|" "$(letra 'Superman (con Dina Rae)' Eminem '' 0)"
es quita_el_invitado 1 "$(grep -c '/search|.*track_name=Superman|' "$TMP/log")"
nueva; echo '{"duration":90,"instrumental":true}' >"$TMP/get"
es duracion_sin_letra "=>90|" "$(letra Tema Ana '' 0)"

nueva; echo '{"syncedLyrics":null,"plainLyrics":"uno\ndos"}' >"$TMP/get"
es sin_tiempos "->uno|->dos|" "$(letra Tema Ana '' 160)"
nueva; echo '{"instrumental":true,"syncedLyrics":null,"plainLyrics":null}' >"$TMP/get"
es instrumental " 0" "$(letra Tema Ana '' 160) $(cat "$TMP/rc")"

# Un fallo de red o de límite no se recuerda como "no hay letra"
nueva; es sin_red " 1" "$(SIN_RED=1 letra Tema Ana '' 160) $(cat "$TMP/rc")"
es limite " 1" "$(CODIGO=429 letra Tema Ana '' 160) $(cat "$TMP/rc")"
echo '{"syncedLyrics":"[00:01.00] ya"}' >"$TMP/get"; es vuelve_a_intentar "1.00>ya|" "$(letra Tema Ana '' 160)"
letra '' Ana '' 1 >/dev/null; es sin_titulo "2 0" "$(cat "$TMP/rc") $(veces)"

exit $fails
