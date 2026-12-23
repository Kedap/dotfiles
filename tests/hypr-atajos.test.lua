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

local function test_tecla()
    assert(atajos.tecla("comunicacion") == "SUPER + SHIFT + D")
    assert(atajos.tecla("terminal") == "SUPER + Return")
    assert(atajos.tecla("mover_der") == "CTRL + SUPER + N")
    assert(atajos.tecla("nada") == nil)
end

-- Caelestia registra estas acciones desde sus variables: deben usar la misma tecla.
local function test_vars_caelestia_coinciden()
    local vars = dofile(raiz .. "/hypr/caelestia/hypr-vars.lua")
    for var, accion in pairs({
        kbCommunicationWs = "comunicacion",
        kbTodoWs = "todo",
        kbTerminal = "terminal",
        kbShowSidebar = "notificaciones",
    }) do
        assert(vars[var] == atajos.tecla(accion),
            var .. " = " .. tostring(vars[var]) .. ", esperaba " .. atajos.tecla(accion))
    end
end

test_teclas_unicas()
test_aplicar_subconjunto()
test_tecla()
test_vars_caelestia_coinciden()
print("OK")
