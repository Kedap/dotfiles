-- Tabla única de atajos: tecla → nombre de acción.
-- Cada perfil (caelestia, lab, lite) entrega su tabla acción → dispatcher
-- y llama a M.aplicar(acciones, hl.bind). Las acciones que un perfil no
-- entrega se ignoran (por ejemplo, caelestia registra comunicacion/todo/
-- terminal/notificaciones desde sus propias variables).
local M = {}

M.teclas = {
    -- Dvorak: d/r/t/n = ← ↓ ↑ →
    { tecla = "SUPER + D", accion = "foco_izq" },
    { tecla = "SUPER + R", accion = "foco_abajo" },
    { tecla = "SUPER + T", accion = "foco_arriba" },
    { tecla = "SUPER + N", accion = "foco_der" },
    { tecla = "CTRL + SUPER + D", accion = "mover_izq" },
    { tecla = "CTRL + SUPER + R", accion = "mover_abajo" },
    { tecla = "CTRL + SUPER + T", accion = "mover_arriba" },
    { tecla = "CTRL + SUPER + N", accion = "mover_der" },

    { tecla = "SUPER + B", accion = "bitwarden" },
    { tecla = "Print", accion = "captura" },
    -- En caelestia lo registra él, con su propio selector
    { tecla = "SUPER + SHIFT + S", accion = "captura_area" },

    -- Movidos de caelestia por el choque con d/r/t/n
    { tecla = "SUPER + SHIFT + D", accion = "comunicacion" },
    { tecla = "SUPER + SHIFT + R", accion = "todo" },
    { tecla = "SUPER + Return", accion = "terminal" },
    { tecla = "SUPER + SHIFT + N", accion = "notificaciones" },
}

function M.aplicar(acciones, bind)
    local n = 0
    for _, e in ipairs(M.teclas) do
        local valor = acciones[e.accion]
        if valor ~= nil then
            bind(e.tecla, valor, e.flags)
            n = n + 1
        end
    end
    return n
end

function M.tecla(accion)
    for _, e in ipairs(M.teclas) do
        if e.accion == accion then return e.tecla end
    end
end

return M
