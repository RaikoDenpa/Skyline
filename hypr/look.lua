local c = require("palette")

local function rgb(hex) return "rgb(" .. hex .. ")" end

hl.config({
    general = {
        layout      = "dwindle",
        gaps_in     = 4,
        gaps_out    = 8, -- drawers in the shell use the same 8px / 2px
        border_size = 2,
        col = {
            active_border   = rgb(c.iris),
            inactive_border = rgb(c.overlay),
        },
        resize_on_border = true,
        snap = { enabled = true },
    },

    decoration = {
        rounding = 0,
        shadow   = { enabled = false },
        blur = {
            size     = 6,
            passes   = 3,
            noise    = 0.02,
            vibrancy = 0.2,
        },
        dim_special = 0.35,
    },

    dwindle = { preserve_split = true },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = rgb(c.base),
        key_press_enables_dpms   = true,
        mouse_move_enables_dpms  = true,
        focus_on_activate        = true,
        -- lets a crashed lockscreen be relaunched from a tty
        allow_session_lock_restore = true,
    },
})

hl.curve("out",   { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("inout", { type = "bezier", points = { { 0.65, 0 }, { 0.35, 1 } } })

hl.animation({ leaf = "global",           enabled = true, speed = 3,   bezier = "out" })
hl.animation({ leaf = "windows",          enabled = true, speed = 3.5, bezier = "out" })
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 3,   bezier = "out", style = "popin 92%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 1.5, bezier = "out", style = "popin 96%" })
hl.animation({ leaf = "fade",             enabled = true, speed = 1.5, bezier = "out" })
hl.animation({ leaf = "border",           enabled = true, speed = 2,   bezier = "out" })
hl.animation({ leaf = "layers",           enabled = true, speed = 2.2, bezier = "out", style = "slide" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.5, bezier = "out", style = "slidevert" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3,   bezier = "inout", style = "slidefadevert 15%" })
