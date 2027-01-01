-- Laptop. Fedora, sesión lite. La instala: ./install.sh --maquina laptop
-- Quita una opción para usar la del perfil. Todas están en maquinas/README.md.
return {
    perfil = "lite",
    distro = "fedora",

    navegador = "firefox",
    editor = false, -- Super+C queda libre. Usa un comando para asignarlo de nuevo.

    kitty_config_perfil = false, -- Conserva la opacidad habitual de Kitty.
    kitty_tema = "ayu-mirage",

    isla = true,
    isla_avisos_fijos = false, -- Solo esperan los agentes que necesitan respuesta.
}
