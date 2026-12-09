local terminal = "kitty"
local files    = "nautilus"
local browser  = "firefox"

local run, win = hl.dsp.exec_cmd, hl.dsp.window

local function super(keys, action, flags) hl.bind("SUPER + " .. keys, action, flags) end
local function shell(name) return hl.dsp.global("skyline:" .. name) end

super("Return", run(terminal))
super("E",      run(files))
super("B",      run(browser))
super("X",      run("code"))
super("M",      run("kitty --class cava cava"))
super("R",      run("rofi -show drun"))
super("C",      run("cliphist list | rofi -dmenu -p clipboard -display-columns 2 | cliphist decode | wl-copy"))
super("period", run("rofi -modes emoji -show emoji"))

super("Space",          shell("launcher"))
super("N",              shell("panel"))
super("D",              shell("dashboard"))
super("Escape",         shell("session"))
super("SHIFT + Escape", run("~/.config/hypr/lock.sh"))

super("Q",         win.close())
super("V",         win.float({ action = "toggle" }))
super("F",         win.fullscreen({ mode = "fullscreen" }))
super("SHIFT + F", win.fullscreen({ mode = "maximized" }))
super("P",         win.pin())
super("T",         hl.dsp.layout("togglesplit"))
super("G",         hl.dsp.group.toggle())
super("Tab",       hl.dsp.group.next())

local directions = {
    { "H", "left",  -40, 0 },
    { "J", "down",  0,   40 },
    { "K", "up",    0,   -40 },
    { "L", "right", 40,  0 },
}
for _, d in ipairs(directions) do
    local letter, dir, x, y = table.unpack(d)
    for _, key in ipairs({ letter, dir }) do
        super(key,              hl.dsp.focus({ direction = dir }))
        super("SHIFT + " .. key, win.move({ direction = dir }))
        super("CTRL + " .. key,  win.resize({ x = x, y = y, relative = true }), { repeating = true })
    end
end

for i = 1, 10 do
    local key = i % 10
    super(key,              hl.dsp.focus({ workspace = i }))
    super("SHIFT + " .. key, win.move({ workspace = i, follow = false }))
end
super("mouse_down", hl.dsp.focus({ workspace = "e-1" }))
super("mouse_up",   hl.dsp.focus({ workspace = "e+1" }))

super("S",         hl.dsp.workspace.toggle_special("scratch"))
super("SHIFT + S", win.move({ workspace = "special:scratch" }))

super("mouse:272", win.drag(),   { mouse = true })
super("mouse:273", win.resize(), { mouse = true })

-- screenshots: region to clipboard, whole output to ~/Pictures
hl.bind("Print", run([[grim -g "$(slurp -d)" - | wl-copy]]))
hl.bind("SHIFT + Print", run([[mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/$(date +%F_%H%M%S).png]]))
super("SHIFT + C", run("hyprpicker -a"))

local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume",  run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86MonBrightnessUp",   run("brightnessctl -e4 -n2 set 5%+"), held)
hl.bind("XF86MonBrightnessDown", run("brightnessctl -e4 -n2 set 5%-"), held)

local locked = { locked = true }
hl.bind("XF86AudioMute",    run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
hl.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)
hl.bind("XF86AudioPlay",    run("playerctl play-pause"), locked)
hl.bind("XF86AudioPause",   run("playerctl play-pause"), locked)
hl.bind("XF86AudioNext",    run("playerctl next"), locked)
hl.bind("XF86AudioPrev",    run("playerctl previous"), locked)
