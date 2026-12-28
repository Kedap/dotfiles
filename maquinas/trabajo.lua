-- PC del trabajo. Fedora, sesión lite. La instala: ./install.sh --maquina trabajo
-- El teclado BY Tech ya está en hypr/shell/lite.lua. Todas las opciones: maquinas/README.md.
return {
    perfil = "lite",
    distro = "fedora",

    -- Sin navegador, la lite abre Firefox Developer Edition y, si falta, Firefox.
    kitty_tema = "ayu-mirage",
    isla_avisos_fijos = true,

    -- `hyprctl monitors` dice los nombres. Sin esto se colocan solos.
    -- monitores = {
    --     { output = "DP-1", mode = "1920x1080@60", position = "0x0", scale = 1 },
    -- },
}
