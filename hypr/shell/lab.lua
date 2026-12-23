-- Entrada del perfil lab: Hyprland --config .../hypr/shell/lab.lua
local DOTFILES = os.getenv("DOTFILES") or (os.getenv("HOME") .. "/Documentos/repos/dotfiles")
package.path = DOTFILES .. "/hypr/shell/?.lua;" .. DOTFILES .. "/hypr/comun/?.lua;" .. package.path

require("nucleo")("lab")
