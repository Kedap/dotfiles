-- Entrada del perfil lite: Hyprland --config .../hypr/shell/lite.lua
local DOTFILES = os.getenv("DOTFILES") or (os.getenv("HOME") .. "/Documentos/repos/dotfiles")
package.path = DOTFILES .. "/hypr/shell/?.lua;" .. DOTFILES .. "/hypr/comun/?.lua;" .. package.path

require("nucleo")("lite")
