-- Config personal de Hyprland (se carga después de la de caelestia).
-- Versionado en $DOTFILES/hypr/caelestia/; ver hypr/README.md.

local DOTFILES = os.getenv("DOTFILES") or (os.getenv("HOME") .. "/Documentos/repos/dotfiles")

hl.config({
    input = {
        kb_layout = "latam",
        -- kb_layout  = "es",
        -- kb_variant = "dvorak",
    },
})

-- Wallpaper aleatorio día/noche cada 3 horas
hl.on("hyprland.start", function()
    hl.exec_cmd(DOTFILES .. "/hypr/comun/wallpaper.fish ~/Wallpapers 10800")
end)
