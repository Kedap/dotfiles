-- Config personal de Hyprland (se carga después de la de caelestia).
-- Versionado en $DOTFILES/hypr/caelestia/; ver hypr/README.md.

local DOTFILES = os.getenv("DOTFILES") or (os.getenv("HOME") .. "/Documentos/repos/dotfiles")
package.path = DOTFILES .. "/hypr/comun/?.lua;" .. package.path

-- Dvorak en Hyprland, salvo en los teclados que ya lo hacen por firmware.
hl.config({
    input = {
        kb_layout  = "latam",
        kb_variant = "dvorak",
        -- Cada atajo sigue la distribución del teclado que lo pulsa. Sin esto
        -- los atajos del Corne se traducirían a Dvorak dos veces.
        resolve_binds_by_sym = true,
    },
})

for _, nombre in ipairs({
    "foostan-corne-v4",
    "foostan-corne-v4-keyboard",
    "foostan-corne-v4-system-control",
    "foostan-corne-v4-consumer-control",
}) do
    hl.device({ name = nombre, kb_layout = "latam", kb_variant = "" })
end

-- Atajos compartidos (hypr/comun/atajos.lua). comunicacion, todo, terminal
-- y notificaciones los registra caelestia desde hypr-vars.lua.
local acciones = {
    bitwarden = hl.dsp.exec_cmd(DOTFILES .. "/hypr/comun/rofi/menu.sh bitwarden"),
    captura = hl.dsp.exec_cmd(DOTFILES .. "/hypr/comun/rofi/menu.sh captura"),
}
for accion, dir in pairs({ izq = "left", abajo = "down", arriba = "up", der = "right" }) do
    acciones["foco_" .. accion] = hl.dsp.focus({ direction = dir })
    acciones["mover_" .. accion] = hl.dsp.window.move({ direction = dir })
end
require("atajos").aplicar(acciones, function(tecla, accion, flags)
    if flags then hl.bind(tecla, accion, flags) else hl.bind(tecla, accion) end
end)

-- Wallpaper aleatorio día/noche cada 3 horas
hl.on("hyprland.start", function()
    hl.exec_cmd(DOTFILES .. "/hypr/comun/wallpaper.fish ~/Wallpapers 10800")
end)
