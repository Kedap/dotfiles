-- Teclado de los tres perfiles.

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
