hl.config({
    input = {
        kb_layout    = "us",
        kb_options   = "", -- "caps:escape" if you're that way inclined
        repeat_delay = 280,
        repeat_rate  = 40,
        follow_mouse = 1,
        touchpad = {
            natural_scroll = true,
            scroll_factor  = 0.6,
        },
    },
    cursor = { hide_on_key_press = true },
})

-- vertical, to match the bar and the workspace animation
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })

hl.env("XCURSOR_THEME", "BreezeX-RosePine-Linux")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
