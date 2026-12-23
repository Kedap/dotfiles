-- Overrides de variables de caelestia (ver ~/.config/hypr/variables.lua)
return {
    terminal   = "kitty",
    browser    = "librewolf",

    -- Launcher en Ctrl+Super+L en vez de soltar Super
    kbLauncher = "CTRL + SUPER + L",

    -- Dvorak: Super+d/r/t/n quedan para moverse (hypr-user.lua), así que
    -- estas cuatro se mueven. Deben coincidir con hypr/comun/atajos.lua
    -- (lo comprueba tests/hypr-atajos.test.lua).
    kbCommunicationWs = "SUPER + SHIFT + D",
    kbTodoWs          = "SUPER + SHIFT + R",
    kbTerminal        = "SUPER + Return",
    kbShowSidebar     = "SUPER + SHIFT + N",

    -- Print abre el menú de capturas (hypr-user.lua)
    kbScreenshot      = "",
}
