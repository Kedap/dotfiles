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
    { tecla = "SUPER + G", accion = "whatsapp" },
    { tecla = "SUPER + A", accion = "agenda" },
    { tecla = "Print", accion = "captura" },

    -- De aquí en adelante solo los usan el lab y la lite: son las teclas de
    -- caelestia, que las registra él mismo. En latam "=" y "\\" piden Shift y no
    -- sirven, por eso tamaño y siguiente canción usan "+" y centrar usa la C.
    { tecla = "SUPER + H", accion = "lanzador" },
    { tecla = "SUPER + V", accion = "portapapeles" },
    { tecla = "SUPER + Period", accion = "emoji" },
    { tecla = "CTRL + ALT + Delete", accion = "sesion" },

    { tecla = "SUPER + Q", accion = "cerrar" },
    { tecla = "SUPER + F", accion = "pantalla_completa" },
    { tecla = "SUPER + ALT + F", accion = "maximizar" },
    { tecla = "SUPER + Space", accion = "flotar" },
    { tecla = "SUPER + ALT + Space", accion = "flotar" },
    { tecla = "SUPER + P", accion = "fijar" },
    { tecla = "CTRL + SUPER + C", accion = "centrar" },
    { tecla = "SUPER + Z", accion = "arrastrar", flags = { mouse = true } },
    { tecla = "SUPER + mouse:272", accion = "arrastrar", flags = { mouse = true } },
    { tecla = "SUPER + X", accion = "redimensionar", flags = { mouse = true } },
    { tecla = "SUPER + mouse:273", accion = "redimensionar", flags = { mouse = true } },
    { tecla = "SUPER + ALT + Left", accion = "angostar", flags = { repeating = true } },
    { tecla = "SUPER + ALT + Right", accion = "ensanchar", flags = { repeating = true } },
    { tecla = "SUPER + ALT + Up", accion = "acortar", flags = { repeating = true } },
    { tecla = "SUPER + ALT + Down", accion = "alargar", flags = { repeating = true } },
    { tecla = "SUPER + Minus", accion = "angostar", flags = { repeating = true } },
    { tecla = "SUPER + plus", accion = "ensanchar", flags = { repeating = true } },
    { tecla = "ALT + Tab", accion = "ventana_siguiente", flags = { repeating = true } },
    { tecla = "SHIFT + ALT + Tab", accion = "ventana_anterior", flags = { repeating = true } },
    { tecla = "SUPER + Comma", accion = "agrupar" },
    { tecla = "SUPER + U", accion = "desagrupar" },

    { tecla = "SUPER + S", accion = "special" },
    { tecla = "SUPER + M", accion = "musica" },
    { tecla = "CTRL + SHIFT + Escape", accion = "sysmon" },
    { tecla = "SUPER + SHIFT + S", accion = "mandar_special" },
    { tecla = "SUPER + ALT + S", accion = "mandar_special" },
    { tecla = "CTRL + SUPER + SHIFT + Up", accion = "mandar_special" },
    { tecla = "CTRL + SUPER + SHIFT + Down", accion = "traer_special" },
    { tecla = "SUPER + Page_Up", accion = "ws_anterior", flags = { repeating = true } },
    { tecla = "SUPER + Page_Down", accion = "ws_siguiente", flags = { repeating = true } },
    { tecla = "CTRL + SUPER + Left", accion = "ws_anterior", flags = { repeating = true } },
    { tecla = "CTRL + SUPER + Right", accion = "ws_siguiente", flags = { repeating = true } },
    { tecla = "SUPER + mouse_up", accion = "ws_anterior" },
    { tecla = "SUPER + mouse_down", accion = "ws_siguiente" },

    { tecla = "SUPER + W", accion = "navegador" },
    { tecla = "SUPER + C", accion = "editor" },
    { tecla = "SUPER + E", accion = "archivos" },
    { tecla = "CTRL + ALT + V", accion = "audio" },

    { tecla = "SUPER + SHIFT + C", accion = "color" },
    { tecla = "SUPER + L", accion = "bloquear", flags = { locked = true } },
    { tecla = "SUPER + SHIFT + L", accion = "suspender", flags = { locked = true } },
    { tecla = "CTRL + ALT + C", accion = "borrar_notificaciones", flags = { locked = true } },

    { tecla = "CTRL + SUPER + Space", accion = "media_pausa", flags = { locked = true } },
    { tecla = "XF86AudioPlay", accion = "media_pausa", flags = { locked = true } },
    { tecla = "XF86AudioPause", accion = "media_pausa", flags = { locked = true } },
    { tecla = "CTRL + SUPER + plus", accion = "media_siguiente", flags = { locked = true } },
    { tecla = "XF86AudioNext", accion = "media_siguiente", flags = { locked = true } },
    { tecla = "CTRL + SUPER + Minus", accion = "media_anterior", flags = { locked = true } },
    { tecla = "XF86AudioPrev", accion = "media_anterior", flags = { locked = true } },
    { tecla = "CTRL + SUPER + Backspace", accion = "media_alto", flags = { locked = true } },
    { tecla = "XF86AudioStop", accion = "media_alto", flags = { locked = true } },
    { tecla = "XF86AudioRaiseVolume", accion = "volumen_sube", flags = { locked = true, repeating = true } },
    { tecla = "XF86AudioLowerVolume", accion = "volumen_baja", flags = { locked = true, repeating = true } },
    { tecla = "SUPER + SHIFT + M", accion = "silencio", flags = { locked = true } },
    { tecla = "XF86AudioMute", accion = "silencio", flags = { locked = true } },
    { tecla = "XF86AudioMicMute", accion = "microfono", flags = { locked = true } },
    { tecla = "XF86MonBrightnessUp", accion = "brillo_sube", flags = { locked = true, repeating = true } },
    { tecla = "XF86MonBrightnessDown", accion = "brillo_baja", flags = { locked = true, repeating = true } },

    -- Movidos de caelestia por el choque con d/r/t/n
    { tecla = "SUPER + SHIFT + D", accion = "comunicacion" },
    { tecla = "SUPER + SHIFT + R", accion = "todo" },
    { tecla = "SUPER + Return", accion = "terminal" },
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
