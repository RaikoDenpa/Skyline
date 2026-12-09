hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

hl.window_rule({
    name     = "xwayland-drag-ghosts",
    match    = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

for _, class in ipairs({
    "org.pulseaudio.pavucontrol",
    "nm-connection-editor",
    "blueman-manager",
    "xdg-desktop-portal-gtk",
    "org.gnome.Calculator",
}) do
    hl.window_rule({ match = { class = "^" .. class:gsub("%.", "\\.") .. "$" }, float = true, center = true })
end

hl.window_rule({ match = { class = "^cava$" }, float = true, center = true, size = { "monitor_w*0.5", "monitor_h*0.3" } })

hl.window_rule({
    match = { title = "^Picture.in.[Pp]icture$" },
    float = true,
    pin   = true,
    size  = { "monitor_w*0.25", "monitor_w*0.14" },
    move  = { "monitor_w*0.75-10", "monitor_h-monitor_w*0.14-10" },
})

hl.window_rule({ match = { fullscreen = true }, idle_inhibit = "fullscreen" })

hl.layer_rule({ match = { namespace = "^skyline:drawer$" }, animation = "slide left" })
hl.layer_rule({ match = { namespace = "^skyline:notify$" }, animation = "slide right" })
hl.layer_rule({ match = { namespace = "^skyline:osd$" },    animation = "fade" })
hl.layer_rule({ match = { namespace = "^rofi$" },           animation = "fade" })
hl.layer_rule({ match = { namespace = "^skyline:wallpaper$" }, no_anim = true })
hl.layer_rule({ match = { namespace = "^skyline:widgets$" },   no_anim = true }) -- fades itself
hl.layer_rule({ match = { namespace = "^selection$" },      no_anim = true }) -- slurp
