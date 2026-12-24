#!/usr/bin/env bash
# Brillo de cada pantalla, de 0 a 100: la de la laptop con brightnessctl y las externas
# con ddcutil (DDC/CI). Lo usan las teclas, la barra y el panel de la isla.
# Uso: brillo.sh sube|baja           de 5 en 5, la pantalla donde estás; si no lo admite, la laptop
#      brillo.sh poner PANTALLA N
#      brillo.sh listar              "PANTALLA N" de las que se dejan cambiar
set -uo pipefail
uso() { echo "uso: brillo.sh sube|baja|listar|poner PANTALLA N" >&2; exit 2; }
case ${1:-} in
  sube | baja | listar) ;;
  poner) [[ ${2:-} =~ ^[A-Za-z0-9-]+$ && ${3:-} =~ ^[0-9]{1,3}$ ]] || uso ;;
  *) uso ;;
esac
dir="${XDG_RUNTIME_DIR:-/tmp}/hypr-brillo" # el id del aviso y el bus de cada pantalla
mkdir -p "$dir"

es_laptop() { [[ $1 == @(eDP|LVDS|DSI)* ]]; }

# La luz de la laptop va del 1 % (0: tenue, nunca apagada) al 100 % en curva: el ojo
# nota mucho más los cambios con poca luz, y así el recorrido se siente parejo.
laptop_leer() { # deja actual y maximo (crudos)
  IFS=, read -r _ _ actual _ maximo < <(brightnessctl -m -c backlight 2>/dev/null) && [ -n "$maximo" ]
}
a_porcentaje() { awk -v v="$1" -v m="$2" 'BEGIN { x = (v / m - 0.01) / 0.99; printf "%d", 100 * sqrt(x > 0 ? x : 0) + 0.5 }'; }
a_crudo() { awk -v p="$1" -v m="$2" 'BEGIN { v = int(m * (0.01 + 0.99 * (p / 100) ^ 2) + 0.5); print (v < 1 ? 1 : v) }'; }

bus_leer() { timeout 5 ddcutil --bus "$1" getvcp 10 --brief 2>/dev/null | awk '$3 == "C" && $5 > 0 { print $4, $5; ok = 1 } END { exit !ok }'; }
externa_leer() { # PANTALLA; deja bus, actual y maximo
  local valor
  # Buscar el bus es lo lento: se recuerda mientras responda
  bus=$(cat "$dir/$1" 2>/dev/null)
  if [ -z "$bus" ] || ! valor=$(bus_leer "$bus"); then
    rm -f "$dir/$1"
    bus=$(timeout 10 ddcutil detect --brief 2>/dev/null | awk -v p="$1" '
      /^[^ ]/ { sirve = /^Display/ }
      /I2C bus:/ { bus = $NF; sub(/.*-/, "", bus) }
      /DRM connector:/ { sub(/^card[0-9]+-/, "", $NF); if (sirve && $NF == p) { print bus; exit } }')
    [ -n "$bus" ] && valor=$(bus_leer "$bus") || return 1
    echo "$bus" >"$dir/$1"
  fi
  read -r actual maximo <<<"$valor"
}

leer() { # PANTALLA → porcentaje
  if es_laptop "$1"; then laptop_leer && a_porcentaje "$actual" "$maximo"
  else externa_leer "$1" && echo $(((actual * 100 + maximo / 2) / maximo)); fi
}
poner() { # PANTALLA N [sube|baja] → porcentaje que quedó
  local n=$(($2 > 100 ? 100 : $2)) v
  if es_laptop "$1"; then
    laptop_leer || return 1
    v=$(a_crudo $n "$maximo")
    # Con pocos niveles el paso siguiente puede caer en el mismo: que cada toque mueva uno
    if [ "${3:-}" = sube ] && [ "$v" -le "$actual" ] && [ "$actual" -lt "$maximo" ]; then v=$((actual + 1)); fi
    if [ "${3:-}" = baja ] && [ "$v" -ge "$actual" ] && [ "$actual" -gt "$(a_crudo 0 "$maximo")" ]; then v=$((actual - 1)); fi
    brightnessctl -q -c backlight set "$v" && a_porcentaje "$v" "$maximo"
  else
    externa_leer "$1" || return 1
    timeout 5 ddcutil --bus "$bus" setvcp 10 $(((n * maximo + 50) / 100)) >/dev/null 2>&1 && echo $n
  fi
}
mover() { # sube|baja PANTALLA → porcentaje que quedó
  local n
  n=$(leer "$2") || return 1
  if [ "$1" = sube ]; then n=$((n / 5 * 5 + 5)); else n=$(((n - 1) / 5 * 5)); fi
  poner "$2" $((n > 100 ? 100 : n)) "$1"
}

mostrar() { # PANTALLA N [NOTA]: en la isla o, si no está, en un aviso
  local nombre=$1
  if timeout 2 quickshell -p "$(dirname "$(readlink -f "$0")")/../quickshell/isla.qml" ipc call isla brillo "$1" "$2" >/dev/null 2>&1; then return; fi
  if es_laptop "$1"; then nombre="la laptop"; fi
  avisar "Brillo de $nombre" "$2 %${3:+ · $3}" "$2"
}
avisar() { # TÍTULO TEXTO [PORCENTAJE]
  local anterior id
  anterior=$(cat "$dir/aviso" 2>/dev/null)
  id=$(notify-send -p -r "${anterior:-0}" -a Brillo -e -t 2000 ${3:+-h "int:value:$3"} "$1" "$2") && echo "$id" >"$dir/aviso"
}
pantallas() { hyprctl monitors -j | jq -r ".[] | $1 .name"; }

exec 9>"$dir/candado"
case $1 in
  listar)
    for p in $(pantallas ''); do if n=$(leer "$p"); then echo "$p $n"; fi; done
    exit 0 ;;
  poner)
    flock -w 5 9 || exit 1
    poner "$2" "$((10#$3))" >/dev/null; exit ;;
esac

# Un monitor tarda en responder: con la tecla sostenida, lo que llega mientras tanto se descarta
flock -n 9 || exit 0
pantalla=$(pantallas 'select(.focused) |')
if n=$(mover "$1" "$pantalla"); then mostrar "$pantalla" "$n"; exit 0; fi
nota="$pantalla no deja cambiarlo desde aquí"
if ! es_laptop "$pantalla" && laptop=$(pantallas '' | grep -m1 -E '^(eDP|LVDS|DSI)') && n=$(mover "$1" "$laptop"); then
  mostrar "$laptop" "$n" "$nota"; exit 0
fi
avisar "Brillo" "$nota. Usa los botones de la pantalla."
exit 1
