# skyline

Hyprland and Quickshell in neon purple. Colours come from the wallpaper, login and
lock are qylock's `pixel-night-city` recoloured to match.

## Install

Any Arch-based PC:

    git clone <this repo> ~/skyline
    ~/skyline/install.sh

It updates the system, installs everything in `packages/`, picks GPU drivers, links
the configs, switches your shell to fish and turns on SDDM. Old configs are kept as
`.bak-*`. Reboot when it's done. On other distros it only does the configs.

Update later with `git pull && ./install.sh`.

## This machine only

Monitors, keyboard layout and extra binds go in `hypr/local.lua`. Git ignores it and
it loads last, so pulls never clash. Extra packages go in `packages/arch.txt` or
`packages/aur.txt`.

## The bar

Each workspace is a floor with six windows, one lit per open app. Purple is
where you are, light pink is everywhere else, red wants attention. Scroll on it to
switch, scroll on the status icons for volume. The clock opens the calendar.

## Widgets

On an empty workspace the desktop shows a clock with the weather, whatever music is
playing (album art, a seek bar, a visualizer) and CPU, memory, temperature and disk.
`Super D` brings the same thing up over your windows, with Do Not Disturb and Stay
Awake switches. While music plays, the bar grows a little equaliser.

The media card follows any player: Spotify, Firefox, mpv. Its accent colour comes
from the album cover. Weather city, Fahrenheit and turning widgets off are in
`quickshell/services/Prefs.qml`.

Spotify is themed with Spicetify. Spotify updates wipe that, so after one runs
`spicetify apply` (or the installer) again.

## Icons

All drawn in `quickshell/widgets/Icon.qml` as two strokes on a 24px grid. Launcher
icons go by app category; set `appGlyphs: false` in `services/Theme.qml` to get the
apps' own icons back.

Wallpaper is `wallpaper/wallpaper.png`, login and lock use `login/background.png` (rerun
the installer after changing that one), the fetch picture is `fastfetch/logo.png` (any
square png).

## Keys

| | |
|:--|:--|
| `Super Return` | kitty |
| `Super Space` | launcher |
| `Super N` | calendar, sound, notifications |
| `Super D` | dashboard |
| `Super Esc` | lock / suspend / log out / power |
| `Super Shift Esc` | lock now |
| `Super E` / `B` / `X` | files / browser / VS Code |
| `Super R` | rofi: apps, run, windows, files |
| `Super C` / `.` | clipboard history / emoji |
| `Super M` | cava |
| `Super Q` | close |
| `Super F` / `Shift F` | fullscreen / maximise |
| `Super V` / `P` / `T` | float / pin / flip split |
| `Super G` / `Tab` | group / next in group |
| `Super HJKL` or arrows | focus, `+Shift` move, `+Ctrl` resize |
| `Super 1–0` | workspace, `+Shift` send window |
| `Super S` | scratchpad, `+Shift` send window |
| `Print` / `Shift Print` | region to clipboard / screen to file |
| `Super Shift C` | colour picker |

## Credits

Login theme and lockscreen by [Darkkal44/qylock](https://github.com/Darkkal44/qylock) (GPL-3.0),
recoloured at install time. Wallpaper belongs to its artist and isn't covered by anything here.
Layout ideas from [Caelestia](https://github.com/caelestia-dots/shell) and
[end-4](https://github.com/end-4/dots-hyprland).
