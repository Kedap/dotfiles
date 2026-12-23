-- Entrada del perfil lite: Hyprland --config .../hypr/shell/lite.lua
local DOTFILES = os.getenv("DOTFILES") or (os.getenv("HOME") .. "/Documentos/repos/dotfiles")
package.path = DOTFILES .. "/hypr/shell/?.lua;" .. DOTFILES .. "/hypr/comun/?.lua;" .. package.path

require("nucleo")("lite")

-- La distribución de ML4W en el teclado del trabajo, directo o con input-remapper.
for _, nombre in ipairs({
    "by-tech-usb-gaming-keyboard", "by-tech-usb-gaming-keyboard-1",
    "by-tech-usb-gaming-keyboard-2", "input-remapper-keyboard",
}) do
    hl.device({ name = nombre, kb_layout = "es", kb_variant = "dvorak" })
end

hl.env("KITTY_CONFIG_DIRECTORY", DOTFILES .. "/hypr/shell/kitty")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.config({ cursor = { enable_hyprcursor = false } })
