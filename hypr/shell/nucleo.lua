-- Núcleo de los perfiles lab y lite: aspecto, teclado, atajos y reglas.
local DOTFILES = os.getenv("DOTFILES") or (os.getenv("HOME") .. "/Documentos/repos/dotfiles")
local CACHE = os.getenv("HOME") .. "/.cache/hypr-shell"
local especiales = require("especiales")

-- Colores que genera el fondo de pantalla. Si faltan o el archivo está mal, los
-- de reserva: la sesión siempre arranca.
local function leer_colores()
    local colores = { primary = "c2c1ff", surface = "131316", surfaceContainer = "1f1f23", onSurfaceVariant = "c7c5d0" }
    local ok, nuevos = pcall(dofile, CACHE .. "/colores.lua")
    if ok and type(nuevos) == "table" then
        for k in pairs(colores) do
            if type(nuevos[k]) == "string" and nuevos[k]:match("^%x%x%x%x%x%x$") then colores[k] = nuevos[k] end
        end
    end
    return colores
end

-- La lite no lleva blur ni sombras, y sus animaciones son cortas: menos GPU y batería.
local function aspecto(c, lite)
    hl.config({
        general = {
            layout      = "dwindle",
            gaps_in     = 5,
            gaps_out    = { top = 61, right = 10, bottom = 10, left = 10 }, -- arriba, los 51 de la barra
            border_size = 1,
            col         = { active_border = "rgba(" .. c.primary .. "e6)", inactive_border = "rgba(" .. c.onSurfaceVariant .. "11)" },
        },
        dwindle = { preserve_split = true },
        decoration = {
            rounding = 15,
            blur     = { enabled = not lite, size = 8, passes = 2, popups = true },
            shadow   = { enabled = not lite, range = 15, render_power = 4, color = "rgba(00000040)" },
        },
        misc = {
            disable_hyprland_logo      = true,
            force_default_wallpaper    = 0,
            background_color           = "rgb(" .. c.surface .. ")",
            focus_on_activate          = false, -- quien pida atención asusta a su fantasma, no te cambia de workspace
            middle_click_paste         = false,
            allow_session_lock_restore = true,
            mouse_move_enables_dpms    = true,
            key_press_enables_dpms     = true,
        },
        ecosystem = { no_update_news = true, no_donation_nag = true },
    })

    hl.curve("salida", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
    hl.curve("entrada", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
    hl.curve("normal", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
    for hoja, a in pairs({
        windowsIn        = { 5, "salida" },
        windowsOut       = { 3, "entrada" },
        windowsMove      = { 6, "normal" },
        layersIn         = { 5, "salida", "slide" },
        layersOut        = { 4, "entrada", "slide" },
        fadeLayers       = { 5, "normal" },
        workspaces       = { 5, "normal" },
        specialWorkspace = { 4, "salida", "slidefadevert 15%" },
        fade             = { 6, "normal" },
        border           = { 6, "normal" },
    }) do
        hl.animation({ leaf = hoja, enabled = true, speed = lite and math.min(a[1], 2) or a[1], bezier = a[2], style = a[3] })
    end
end

local function teclado()
    require("teclado")
    hl.config({
        input = {
            repeat_delay   = 250,
            repeat_rate    = 35,
            focus_on_close = 1,
            touchpad       = { natural_scroll = true, disable_while_typing = true, scroll_factor = 0.3 },
        },
        binds    = { scroll_event_delay = 0 },
        gestures = { workspace_swipe_distance = 700, workspace_swipe_cancel_ratio = 0.15 },
    })
    hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
end

-- La lite usa Firefox Developer Edition. El RPM de Mozilla y Arch lo llaman distinto.
local FIREFOX_DEV = [[for n in firefox-devedition firefox-developer-edition; do command -v $n >/dev/null && exec $n; done
notify-send "Navegador" "Falta Firefox Developer Edition"]]

local function atajos(lite)
    local d, w = hl.dsp, hl.dsp.window
    local function menu(modo) return d.exec_cmd(DOTFILES .. "/hypr/comun/rofi/menu.sh " .. modo) end
    local function special(nombre) return function() especiales.alternar(nombre) end end
    local function tamano(x, y) return w.resize({ x = x, y = y, relative = true }) end
    local acciones = {
        lanzador = menu("apps"),
        bitwarden = menu("bitwarden"),
        whatsapp = menu("whatsapp"),
        agenda = menu("agenda"),
        portapapeles = menu("portapapeles"),
        emoji = menu("emoji"),
        captura = menu("captura"),
        sesion = menu("sesion"),
        borrar_notificaciones = d.exec_cmd("pgrep -x mako && makoctl dismiss --all || quickshell -p " .. DOTFILES .. "/hypr/shell/quickshell/isla.qml ipc call isla borrar"),

        cerrar = w.close(),
        pantalla_completa = w.fullscreen({ mode = "fullscreen" }),
        maximizar = w.fullscreen({ mode = "maximized" }),
        flotar = w.float(),
        fijar = w.pin(),
        centrar = w.center(),
        arrastrar = w.drag(),
        redimensionar = w.resize(),
        angostar = tamano(-80, 0),
        ensanchar = tamano(80, 0),
        acortar = tamano(0, -80),
        alargar = tamano(0, 80),
        ventana_siguiente = w.cycle_next(),
        ventana_anterior = w.cycle_next({ next = false }),
        agrupar = d.group.toggle(),
        desagrupar = w.move({ out_of_group = true }),

        comunicacion = special("comunicacion"),
        todo = special("todo"),
        musica = special("musica"),
        sysmon = special("sysmon"),
        special = special("special"),
        mandar_special = w.move({ workspace = "special:special", follow = false }),
        traer_special = w.move({ workspace = "e+0" }),
        ws_anterior = d.focus({ workspace = "-1" }),
        ws_siguiente = d.focus({ workspace = "+1" }),

        terminal = d.exec_cmd("kitty"),
        navegador = d.exec_cmd(lite and FIREFOX_DEV or "librewolf"),
        editor = d.exec_cmd("command -v codium >/dev/null && exec codium || exec kitty nvim"),
        archivos = d.exec_cmd("thunar"),
        audio = d.exec_cmd("pavucontrol"),

        color = d.exec_cmd("hyprpicker -a"),
        bloquear = d.exec_cmd(DOTFILES .. "/hypr/shell/bin/bloquear.sh"),
        suspender = d.exec_cmd(DOTFILES .. "/hypr/shell/bin/modo.sh no; systemctl suspend"),

        media_pausa = d.exec_cmd("playerctl play-pause"),
        media_siguiente = d.exec_cmd("playerctl next"),
        media_anterior = d.exec_cmd("playerctl previous"),
        media_alto = d.exec_cmd("playerctl stop"),
        volumen_sube = d.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 10%+"),
        volumen_baja = d.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%-"),
        silencio = d.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
        microfono = d.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
        brillo_sube = d.exec_cmd(DOTFILES .. "/hypr/shell/bin/brillo.sh sube"),
        brillo_baja = d.exec_cmd(DOTFILES .. "/hypr/shell/bin/brillo.sh baja"),
    }
    for sufijo, dir in pairs({ izq = "left", abajo = "down", arriba = "up", der = "right" }) do
        acciones["foco_" .. sufijo] = d.focus({ direction = dir })
        acciones["mover_" .. sufijo] = w.move({ direction = dir })
        hl.bind("SUPER + " .. dir, d.focus({ direction = dir }))
        hl.bind("SUPER + SHIFT + " .. dir, w.move({ direction = dir }))
    end
    require("atajos").aplicar(acciones, function(tecla, accion, flags)
        if flags then hl.bind(tecla, accion, flags) else hl.bind(tecla, accion) end
    end)

    for i = 1, 10 do
        local function numero(mods, grupo, dispatcher)
            hl.bind(mods .. " + " .. i % 10, function()
                local ws = hl.get_active_workspace()
                hl.dispatch(dispatcher(especiales.destino(ws and ws.id, i, grupo)))
            end)
        end
        local function ir(n) return d.focus({ workspace = n }) end
        local function mandar(n) return w.move({ workspace = n }) end
        numero("SUPER", false, ir)
        numero("CTRL + SUPER", true, ir)
        numero("SUPER + ALT", false, mandar)
        numero("CTRL + SUPER + ALT", true, mandar)
        numero("SUPER + SHIFT", false, function(n) return w.move({ workspace = n, follow = false }) end)
    end
end

local function reglas(lite)
    especiales.reglas(lite)
    local function flotante(match, ancho, alto)
        hl.window_rule({
            match = match,
            float = true,
            center = true,
            size = ancho and ("(monitor_w*%s) (monitor_h*%s)"):format(ancho, alto) or nil,
        })
    end
    flotante({ class = "org.pulseaudio.pavucontrol|nm-connection-editor|blueman-manager" }, 0.5, 0.6)
    flotante({ title = "(Open|Save|Select|Abrir|Guardar|Seleccionar|Elegir)( .*)?", modal = true }, 0.6, 0.7)
    flotante({ class = "yad|zenity|imv|feh|org.gnome.FileRoller" })
    hl.window_rule({
        match = { title = "Picture.in.[Pp]icture|Imagen en imagen" },
        float = true,
        pin = true,
        keep_aspect_ratio = true,
        move = "(monitor_w*0.98-window_w) (monitor_h*0.97-window_h)",
    })
    for _, capa in ipairs({ "hyprpicker", "selection" }) do -- elegir color y área
        hl.layer_rule({ match = { namespace = capa }, no_anim = true })
    end
end

return function(perfil)
    -- GDM puede iniciar la sesión sin el directorio de pipx (rofi-rbw).
    local bin, path = os.getenv("HOME") .. "/.local/bin", os.getenv("PATH") or "/usr/local/bin:/usr/bin"
    if not (":" .. path .. ":"):find(":" .. bin .. ":", 1, true) then hl.env("PATH", path .. ":" .. bin) end
    hl.env("HYPR_PERFIL", perfil)
    hl.env("DOTFILES", DOTFILES) -- las órdenes de la barra lo usan
    hl.env("HYPR_ESQUEMA", CACHE .. "/esquema.json") -- colores de rofi (comun/rofi/comun.sh)
    hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
    hl.env("XDG_SESSION_TYPE", "wayland")
    hl.env("QT_QPA_PLATFORM", "wayland;xcb")
    hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
    hl.env("QT_QPA_PLATFORMTHEME", "qtengine") -- como en caelestia; si no está, Qt usa el suyo
    hl.env("XCURSOR_SIZE", "24")

    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
    aspecto(leer_colores(), perfil == "lite")
    teclado()
    atajos(perfil == "lite")
    reglas(perfil == "lite")
    hl.on("hyprland.start", function() hl.exec_cmd(DOTFILES .. "/hypr/shell/bin/arranque.sh") end)
end
