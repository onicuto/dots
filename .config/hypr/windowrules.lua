-- Window rules (migrated from windowrules.conf and hyprland.conf)

-- Ignore maximize requests from apps
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name   = "steam-settings",
    match  = { class = "^(steam)$", title = "^(Настройки|Settings)$" },
    float  = true,
    center = true,
    size   = "800 600",
})

hl.window_rule({
    name      = "zen-workspace",
    match     = { class = "^(zen)$" },
    workspace = "2",
})

hl.window_rule({
    name      = "telegram-layout",
    match     = { class = "^(org.telegram.desktop)$" },
    workspace = "3",
    move      = "954 36",
    size      = "960 1038",
    float     = true,
})

hl.window_rule({
    name      = "apple-music-layout",
    match     = { class = "^(chrome-blgdilankhbcpipclgpdndahbehalgkh.*|crx_blgdilankhbcpipclgpdndahbehalgkh)$" },
    workspace = "3",
    move      = "6 36",
    size      = "940 704",
    float     = true,
})

hl.window_rule({
    name   = "hyprsettings-float",
    match  = { class = "^(org.hyprland.hyprsettings)$" },
    float  = true,
    center = true,
    size   = "960 650",
})

-- Minecraft optimizations for smooth framerate & low latency
hl.window_rule({
    name         = "minecraft-title-opt",
    match        = { title = "^(Minecraft.*)$" },
    idle_inhibit = "focus",
    no_blur      = true,
    no_shadow    = true,
    immediate    = true,
})

hl.window_rule({
    name         = "minecraft-class-opt",
    match        = { class = "^(minecraft)$" },
    idle_inhibit = "focus",
    no_blur      = true,
    no_shadow    = true,
    immediate    = true,
})
