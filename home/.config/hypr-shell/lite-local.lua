-- Ajustes de Hyprland (lite) para este equipo. Quita una opción para usar la del perfil.
return {
    navegador = "firefox",
    editor = false, -- Super+C queda libre. Usa un comando para asignarlo de nuevo.
    isla_avisos_fijos = true, -- Los avisos de tmux-agent esperan un clic.
    kitty_config_perfil = false, -- Conserva la opacidad habitual de Kitty.
    kitty_tema = "ayu-mirage", -- "ayu-mirage", "kanagawa" o false para los colores habituales.

    -- teclado = { kb_layout = "latam", kb_variant = "dvorak" },
    -- Las excepciones por dispositivo se declaran en hypr/shell/lite.lua y hypr/comun/teclado.lua.
}
