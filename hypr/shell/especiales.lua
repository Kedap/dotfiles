-- Special workspaces con sus apps, y workspaces en grupos de diez.
local DOTFILES = os.getenv("DOTFILES") or (os.getenv("HOME") .. "/Documentos/repos/dotfiles")
local M = {}

-- "clase" va en minúsculas y vale como expresión de Hyprland y como patrón de Lua.
M.apps = {
    comunicacion = {
        { clase = "thunderbird", comando = "thunderbird" },
        { clase = "whatsapp", comando = DOTFILES .. "/hypr/shell/bin/whatsapp.sh" },
    },
    musica = {
        { clase = "youtube[ -]music", comando = "youtube-music-desktop-app" },
    },
    sysmon = {
        { clase = "btop", comando = "kitty --class btop btop" },
    },
    todo = {},
    special = {},
}

local lite = false -- la lite no abre Thunderbird y le da a WhatsApp el lado grande

local lanzadas = {} -- clase → hora: una app tarda en abrir su ventana

local function abierta(clase)
    for _, v in ipairs(hl.get_windows()) do
        if (v.class or ""):lower():find(clase) then return true end
    end
    return false
end

-- Muestra u oculta el special. Al mostrarlo abre las apps que falten.
function M.alternar(nombre)
    local activo = hl.get_active_special_workspace()
    local oculto = not (activo and activo.name == "special:" .. nombre)
    hl.dispatch(hl.dsp.workspace.toggle_special(nombre))
    if not oculto then return end
    for _, app in ipairs(M.apps[nombre]) do
        local omitir = lite and app.clase == "thunderbird"
        if not omitir and os.time() - (lanzadas[app.clase] or 0) > 15 and not abierta(app.clase) then
            lanzadas[app.clase] = os.time()
            hl.exec_cmd(app.comando)
        end
    end
end

-- WhatsApp y correo conservan su lugar aunque cambie el orden de arranque.
local function comunicacion(ctx)
    local ventanas = ctx.targets
    if #ventanas == 2 and ventanas[1].window and ventanas[2].window then
        local a, b = ventanas[1], ventanas[2]
        if a.window.class:lower():find("thunderbird") then a, b = b, a end
        if a.window.class:lower() == "whatsapp" and b.window.class:lower():find("thunderbird") then
            local ancho = lite and 0.62 or 0.38
            a:place(ctx:split(ctx.area, "left", ancho))
            b:place(ctx:split(ctx.area, "right", 1 - ancho))
            return
        end
    end
    for i, t in ipairs(ventanas) do t:place(ctx:column(i, #ventanas)) end
end

-- Las apps van a su special aunque se abran desde otro lado.
function M.reglas(es_lite)
    lite = es_lite
    hl.layout.register("comunicacion", { recalculate = comunicacion })
    hl.workspace_rule({ workspace = "special:comunicacion", layout = "lua:comunicacion" })
    for nombre, apps in pairs(M.apps) do
        for _, app in ipairs(apps) do
            hl.window_rule({ match = { class = "(?i).*" .. app.clase .. ".*" }, workspace = "special:" .. nombre })
        end
    end
end

-- Los workspaces van en grupos de diez. Tecla i desde el workspace "actual":
-- el i-ésimo de su grupo o, con "grupo", el mismo lugar del grupo i.
function M.destino(actual, i, grupo)
    if type(actual) ~= "number" or actual < 1 then actual = 1 end
    local lugar = (actual - 1) % 10 + 1
    if grupo then return (i - 1) * 10 + lugar end
    return actual - lugar + i
end

return M
