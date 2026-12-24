#!/usr/bin/env bash
# Agenda una reunión con la frase "Junta con Ana mañana a las 12pm por 1 hora": ver agenda.py.
set -euo pipefail
AQUI=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
source "$AQUI/comun.sh"
preparar_colores
exec "$AQUI/agenda.py"
