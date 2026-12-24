#!/usr/bin/env bash
# Letra de una canción, de LRCLIB (https://lrclib.net), una base libre y sin cuenta.
# Uso: letras.sh TÍTULO ARTISTA ÁLBUM SEGUNDOS
# Imprime "segundos<TAB>línea", o "-<TAB>línea" si no tiene tiempos; nada si no hay letra.
# Con SEGUNDOS en 0 (el reproductor no lo dice) empieza por "=<TAB>duración", si se sabe.
# Falla solo si no pudo preguntar. Lo encontrado queda en ~/.cache/hypr-shell/letras.
set -euo pipefail
titulo=${1:-} artista=${2:-} album=${3:-} dura=${4:-0}
[ -n "$titulo" ] || { echo "uso: letras.sh TÍTULO ARTISTA ÁLBUM SEGUNDOS" >&2; exit 2; }
dura=${dura%%[.,]*}
[[ $dura =~ ^[0-9]{1,5}$ ]] || dura=0

dir="${XDG_CACHE_HOME:-$HOME/.cache}/hypr-shell/letras"
mkdir -p "$dir"
guardada="$dir/$(printf '%s\n' "$titulo" "$artista" "$dura" | sha1sum | cut -c1-40)"
# Si no había letra, se vuelve a preguntar al día siguiente: alguien pudo subirla
if [ -s "$guardada" ] || [ -n "$(find "$guardada" -mtime -1 2>/dev/null)" ]; then cat "$guardada"; exit 0; fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pedir() { # get|search CAMPO=VALOR...: deja $tmp/$1; 1 si no está; termina si no pudo preguntar
  local que=$1 codigo datos=() d
  shift
  for d in "$@"; do [ -z "${d#*=}" ] || datos+=(--data-urlencode "$d"); done
  codigo=$(curl -sS --proto '=https' --max-time 10 -A 'hypr-isla/1.0' -o "$tmp/$que" -w '%{http_code}' -G "${datos[@]}" "https://lrclib.net/api/$que") || exit 1
  case $codigo in 200) ;; 400 | 404) return 1 ;; *) echo "letras.sh: LRCLIB respondió $codigo" >&2; exit 1 ;; esac
}
campo() { jq -r "$1 // empty" "$tmp/letra" 2>/dev/null || true; }

echo '{}' >"$tmp/letra"
if pedir get "track_name=$titulo" "artist_name=$artista" "album_name=$album" "duration=${dura/#0/}"; then cp "$tmp/get" "$tmp/letra"; fi
if [ -z "$(campo .syncedLyrics)" ] && [ "$(campo .instrumental)" != true ]; then
  # YouTube adorna los nombres: "Tema (Official Video) [4K]", "Ana - Topic"
  limpio=$(sed -E 's/ *[([][^])]*(official|oficial|video|audio|lyric|letra|visuali|remaster|4k|hd|feat|ft\.|con |with )[^])]*[])]//Ig; s/ *\[[^]]*\]//g; s/ +(feat|ft)\..*//I' <<<"$titulo")
  quien=$(sed -E 's/ - Topic$//; s/VEVO$//; s/(, | & | feat\. | ft\. ).*//I' <<<"$artista")
  if pedir search "track_name=${limpio:-$titulo}" "artist_name=$quien"; then
    # Otra versión tendría los tiempos corridos: tiene que durar lo mismo
    # Si no se sabe cuánto dura, la duración que más se repite
    jq --argjson d "$dura" '(if $d > 0 then $d else (map(.duration // 0 | round | select(. > 0)) | group_by(.) | max_by(length)[0]) // 0 end) as $d
      | map(select($d == 0 or ((.duration // 0) - $d | fabs) <= 3))
      | (map(select(.syncedLyrics)) + map(select(.plainLyrics)))[0] // empty' "$tmp/search" >"$tmp/otra" 2>/dev/null || true
    if [ -s "$tmp/otra" ]; then cp "$tmp/otra" "$tmp/letra"; fi
  fi
fi

{
  if [ "$dura" = 0 ]; then campo '.duration | select(. > 0) | round' | sed 's/^/=\t/'; fi
  if [ -n "$(campo .syncedLyrics)" ]; then
    # Una línea puede repetirse en varios momentos: [00:20.00][00:05.10] Coro
    campo .syncedLyrics | tr -d '\r' | awk '{
      n = 0
      while (match($0, /^ *\[[0-9]+:[0-9.]+\]/)) {
        split(substr($0, 1, RLENGTH), m, /[^0-9.]+/); t[++n] = sprintf("%.2f", m[2] * 60 + m[3]); $0 = substr($0, RLENGTH + 1)
      }
      gsub(/<[0-9:.]+>/, ""); gsub(/\t/, " "); gsub(/^ +| +$/, "")
      for (i = 1; i <= n; i++) print t[i] "\t" $0
    }' | sort -s -n -k1,1
  else
    campo .plainLyrics | tr -d '\r' | tr '\t' ' ' | sed 's/^/-\t/'
  fi
} >"$tmp/lista"
mv "$tmp/lista" "$guardada"
# Solo las 300 últimas
find "$dir" -type f -printf '%T@ %p\n' | sort -rn | tail -n +301 | cut -d' ' -f2- | xargs -r -d '\n' rm -f
cat "$guardada"
