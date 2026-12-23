#!/usr/bin/env bash
# Para el bloqueo: si Bloq Mayús está activado (true/false) y, en otra línea, qué
# distribución escribe. Con Dvorak y latam a la vez, saberlo evita errores en la contraseña.
hyprctl devices -j | jq -r '(any(.keyboards[]; .capsLock)),
  ([.keyboards[] | select(.main)][0].active_keymap // "" |
    {"Spanish (Dvorak)": "Dvorak español", "Spanish (Latin American, Dvorak)": "Dvorak latino", "Spanish (Latin American)": "Español latino"}[.] // .)'
