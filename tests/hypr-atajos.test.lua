-- Pruebas de hypr/comun/atajos.lua (y de que caelestia use las mismas teclas).
-- Uso: lua tests/hypr-atajos.test.lua
local raiz = arg[0]:match("^(.*)/tests/[^/]+$") or "."
package.path = raiz .. "/hypr/comun/?.lua;" .. package.path
local atajos = require("atajos")

local function norm(t) return (t:gsub("%s+", ""):lower()) end

local function test_teclas_unicas()
    local vistas = {}
    for _, e in ipairs(atajos.teclas) do
        local k = norm(e.tecla)
        assert(not vistas[k], "tecla repetida: " .. e.tecla)
        vistas[k] = true
    end
end

local function test_aplicar_subconjunto()
    local recibidas = {}
    local n = atajos.aplicar({ foco_izq = "X", bitwarden = "Y" }, function(tecla, valor)
        recibidas[tecla] = valor
    end)
    assert(n == 2, "esperaba 2 atajos, hubo " .. tostring(n))
    assert(recibidas["SUPER + D"] == "X", "foco_izq no quedó en SUPER + D")
    assert(recibidas["SUPER + B"] == "Y", "bitwarden no quedó en SUPER + B")
end

local function vars_caelestia() return dofile(raiz .. "/hypr/caelestia/hypr-vars.lua") end

local function test_tecla()
    assert(atajos.tecla("comunicacion") == "SUPER + SHIFT + D")
    assert(atajos.tecla("terminal") == "SUPER + Return")
    assert(atajos.tecla("mover_der") == "CTRL + SUPER + N")
    assert(atajos.tecla("lanzador") == "SUPER + H")
    assert(atajos.tecla("whatsapp") == "SUPER + G")
    assert(atajos.tecla("agenda") == "SUPER + A")
    -- caelestia usa estas tres de fábrica
    assert(atajos.tecla("bloquear") == "SUPER + L")
    assert(vars_caelestia().kbLock == nil)
    assert(atajos.tecla("portapapeles") == "SUPER + V")
    assert(atajos.tecla("navegador") == "SUPER + W")
    assert(atajos.tecla("nada") == nil)
end

-- Caelestia registra estas acciones desde sus variables: deben usar la misma tecla.
local function test_vars_caelestia_coinciden()
    local vars = dofile(raiz .. "/hypr/caelestia/hypr-vars.lua")
    for var, accion in pairs({
        kbCommunicationWs = "comunicacion",
        kbTodoWs = "todo",
        kbTerminal = "terminal",
    }) do
        assert(vars[var] == atajos.tecla(accion),
            var .. " = " .. tostring(vars[var]) .. ", esperaba " .. atajos.tecla(accion))
    end
    -- Print es el menú de capturas; caelestia no debe registrarlo también.
    assert(atajos.tecla("captura") == "Print", "captura no está en Print")
    assert(vars.kbScreenshot == "", "caelestia todavía registra Print")
    assert(atajos.tecla("mandar_special") == "SUPER + SHIFT + S")
    assert(atajos.tecla("flotar") == "SUPER + Space")
end

-- Hyprland resuelve los atajos con la distribución global, no con la del
-- teclado. Con excepciones por teclado, sin resolve_binds_by_sym el Corne
-- escribe bien pero sus atajos se traducen a Dvorak dos veces.
local function test_atajos_siguen_a_cada_teclado()
    local input, excepciones, teclas = {}, 0, {}
    local function nada() return setmetatable({}, { __index = function() return nada end }) end
    _G.hl = {
        config = function(c) for k, v in pairs(c.input or {}) do input[k] = v end end,
        device = function(d) if d.kb_variant ~= input.kb_variant then excepciones = excepciones + 1 end end,
        bind = function(tecla) teclas[tecla] = true end, on = nada, exec_cmd = nada,
        dsp = { exec_cmd = nada, focus = nada, window = { move = nada } },
    }
    dofile(raiz .. "/hypr/caelestia/hypr-user.lua")
    _G.hl = nil
    assert(teclas["SUPER + G"], "caelestia no abre los chats de WhatsApp")
    assert(excepciones > 0, "esperaba teclados con distribución propia")
    assert(input.resolve_binds_by_sym == true, "falta input.resolve_binds_by_sym = true")
end

test_teclas_unicas()
test_aplicar_subconjunto()
test_tecla()
test_vars_caelestia_coinciden()
test_atajos_siguen_a_cada_teclado()
print("OK")
