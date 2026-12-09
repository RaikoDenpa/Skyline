#!/usr/bin/env bash
# Safe to run again after every `git pull`. Asks for your sudo password, then
# nothing else.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
data=$HOME/.local/share
qylock=$data/qylock
locker=$data/quickshell-lockscreen
notes=()

say()  { printf '\n\e[1;35m%s\e[0m\n' "$*"; }
note() { notes+=("$*"); }
die()  { echo "error: $*" >&2; exit 1; }
has()  { command -v "$1" >/dev/null; }
list() { sed 's/#.*//' "$1" | xargs -n1; }

[[ $EUID -ne 0 ]] || die "run this as your user, it calls sudo when it needs to"

sudo -v
while sleep 50; do sudo -n true; done >/dev/null 2>&1 &
keepalive=$!
trap 'kill $keepalive 2>/dev/null || true' EXIT

# --- packages ---------------------------------------------------------------

# --ask 4 lets pacman swap out conflicting packages, e.g. pulseaudio
pac() { sudo pacman --noconfirm --ask 4 "$@"; }

# not grep -q: it hangs up on pacman early and pipefail calls that a failure
has_nvidia() { pacman -Qq | grep nvidia-utils >/dev/null; }

gpu_packages() {
    local gpus id base
    gpus=$(lspci -nn | grep -E 'VGA|3D|Display' || true)
    echo mesa
    if [[ $gpus == *'[1002:'* ]]; then echo vulkan-radeon; fi
    if [[ $gpus == *'[8086:'* ]]; then echo vulkan-intel intel-media-driver; fi

    id=$(grep -oP '\[10de:\K[0-9a-f]{4}' <<<"$gpus" | head -n1 || true)
    [[ -n $id ]] || return 0
    if has_nvidia; then return 0; fi
    # the open modules start at Turing (GTX 16 / RTX 20)
    if ((16#$id >= 16#1e00)); then
        echo nvidia-open-dkms nvidia-utils egl-wayland
        for base in /usr/lib/modules/*/pkgbase; do
            [[ -e $base ]] && echo "$(<"$base")-headers"
        done
    fi
}

install_arch() {
    local wanted missing known install skipped helper
    say "Updating the system"
    pac -Syu
    pac -S --needed pciutils

    mapfile -t wanted < <(list "$here/packages/arch.txt"; gpu_packages | xargs -n1)
    # -T respects "provides", so quickshell-git and friends are left alone
    mapfile -t missing < <(pacman -T "${wanted[@]}" || true)
    if ((${#missing[@]})); then
        known=$(pacman -Slq | sort -u)
        mapfile -t install < <(printf '%s\n' "${missing[@]}" | sort -u | comm -12 - <(echo "$known"))
        skipped=$(printf '%s\n' "${missing[@]}" | sort -u | comm -23 - <(echo "$known") | xargs)
        [[ -z $skipped ]] || note "Not in your repos, skipped: $skipped"
        say "Installing ${#install[@]} packages"
        if ((${#install[@]})); then pac -S --needed "${install[@]}"; fi
    fi

    if lspci -nn | grep -E '(VGA|3D).*\[10de:' >/dev/null && ! has_nvidia; then
        note "Your NVIDIA card is older than the current driver supports. It's on nouveau for now; see https://wiki.archlinux.org/title/NVIDIA for the legacy driver."
    fi

    # a failed AUR build shouldn't sink the rest
    mapfile -t wanted < <(list "$here/packages/aur.txt")
    mapfile -t missing < <(pacman -T "${wanted[@]}" || true)
    ((${#missing[@]})) || return 0
    say "AUR: ${missing[*]}"
    if ! has yay && ! has paru; then
        helper=$(mktemp -d)
        if ! (git clone --depth 1 https://aur.archlinux.org/yay.git "$helper/yay" && cd "$helper/yay" && makepkg -si --noconfirm); then
            note "Couldn't build yay, so these are missing: ${missing[*]}"
        fi
        rm -rf "$helper"
    fi
    local pkg
    for pkg in "${missing[@]}"; do
        if has paru; then
            paru -S --needed --noconfirm --skipreview "$pkg" || note "AUR build failed: $pkg"
        elif has yay; then
            yay -S --needed --noconfirm --answerdiff None --answerclean None "$pkg" || note "AUR build failed: $pkg"
        fi
    done
}

if has pacman; then
    install_arch
else
    note "Not an Arch-based distro, so no packages were installed. The list is in packages/."
fi
for cmd in quickshell git fish; do has "$cmd" || die "$cmd is missing"; done

# --- qylock -----------------------------------------------------------------

say "Login and lock screen"
if [[ -d $qylock/.git ]]; then
    if git -C "$qylock" fetch -q --depth 1 origin; then
        git -C "$qylock" reset -q --hard FETCH_HEAD
    else
        note "Couldn't update qylock, kept the copy you have."
    fi
else
    # sparse, because all forty themes together are over 600MB
    git clone -q --depth 1 --filter=blob:none --sparse https://github.com/Darkkal44/qylock "$qylock"
    git -C "$qylock" sparse-checkout set quickshell-lockscreen themes/pixel-night-city
fi

# our recolour lives next to the original, so upstream stays pristine
theme=$qylock/themes/skyline
rm -rf "$theme"
cp -r "$qylock/themes/pixel-night-city" "$theme"
sed -i \
    -e 's/#50c8d8/#c3a2f2/' \
    -e 's/#d06880/#79b5f5/' \
    -e 's/#e8e4f0/#e4e0f6/' \
    -e 's/#8050c8d8/#80c3a2f2/' \
    -e 's/color: "black"; opacity: 0.3 /color: "#2b1a4a"; opacity: 0.12 /' \
    -e 's/model: 40$/model: 0/' \
    "$theme/Main.qml"
# login box goes under the clock, the middle of the picture is taken
sed -i \
    -e 's/anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 80 \* s/anchors.top: parent.top; anchors.left: parent.left; anchors.topMargin: 250 * s; anchors.leftMargin: 60 * s/' \
    -e 's/width: 360 \* s; spacing: 30 \* s/width: 270 * s; spacing: 12 * s/' \
    -e '/User Field/,/width: unt/ s/anchors.horizontalCenter: parent.horizontalCenter/anchors.left: parent.left/' \
    -e 's/TextInput.AlignHCenter/TextInput.AlignLeft/' \
    -e 's/anchors.centerIn: parent; text: "CONNECTING..."/anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; text: "CONNECTING..."/' \
    -e '/id: err;/ s/anchors.horizontalCenter: parent.horizontalCenter/anchors.left: parent.left/' \
    "$theme/Main.qml"
sed -i 's/pixel-night-city/skyline/' "$theme/metadata.desktop"
sed -i -e 's/^background=.*/background=background.png/' -e 's/^type=.*/type=image/' "$theme/theme.conf"
rm "$theme/bg.mp4"
cp "$here"/login/* "$theme/"

rm -rf "$locker"
cp -r "$qylock/quickshell-lockscreen" "$locker"
ln -s "$qylock/themes" "$locker/themes_link"
chmod +x "$locker/lock.sh"

sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
sudo rm -rf /usr/share/sddm/themes/skyline
sudo cp -r "$theme" /usr/share/sddm/themes/skyline
sudo chmod -R a+rX /usr/share/sddm/themes/skyline
sudo tee /etc/sddm.conf.d/zz-skyline.conf >/dev/null <<'CONF'
[Theme]
Current=skyline

# Uncomment if an on-screen keyboard keeps popping up at login
#[General]
#InputMethod=
CONF
if grep -qs '^[[:space:]]*Current[[:space:]]*=' /etc/sddm.conf; then
    note "/etc/sddm.conf sets its own theme and wins over this one. Remove its Current= line."
fi

# --- dotfiles ---------------------------------------------------------------

say "Config files"

# link SRC DEST, moving anything already at DEST out of the way
link() {
    if [[ -L $2 && $(readlink -f "$2") == "$1" ]]; then return; fi
    if [[ -e $2 || -L $2 ]]; then
        local old
        old=$2.bak-$(date +%s)
        mv "$2" "$old"
        echo "kept your old ${2/#$HOME/\~} as ${old/#$HOME/\~}"
    fi
    mkdir -p "$(dirname "$2")"
    ln -s "$1" "$2"
}

# seed SRC DEST, for files that apps like to rewrite
seed() {
    if [[ ! -e $2 ]]; then
        mkdir -p "$(dirname "$2")"
        cp "$1" "$2"
    fi
}

if [[ ! -e $here/hypr/local.lua ]]; then
    cp "$here/hypr/local.example.lua" "$here/hypr/local.lua"
    layout=$(localectl status 2>/dev/null | sed -n 's/.*X11 Layout: //p' || true)
    if [[ $layout =~ ^[a-z,]+$ && $layout != us ]]; then
        printf '\nhl.config({ input = { kb_layout = "%s" } })\n' "$layout" >>"$here/hypr/local.lua"
    fi
fi

for dir in hypr kitty fastfetch rofi; do link "$here/$dir" "$config/$dir"; done
link "$here/quickshell" "$config/quickshell/skyline"
link "$here/fish/skyline.fish" "$config/fish/conf.d/skyline.fish"
link "$here/cava/config" "$config/cava/config"
link "$here/mpv/mpv.conf" "$config/mpv/mpv.conf"
link "$here/btop/skyline.theme" "$config/btop/themes/skyline.theme"
seed <(printf 'color_theme = "skyline"\ntheme_background = False\n') "$config/btop/btop.conf"

link "$here/wallpaper/wallpaper.png" "$data/skyline/wallpaper.png"

# vs code claims folders, hand them back to the file manager
if has xdg-mime && ! grep -qs '^inode/directory=' "$config/mimeapps.list"; then
    xdg-mime default org.gnome.Nautilus.desktop inode/directory || true
fi
if has xdg-user-dirs-update; then xdg-user-dirs-update; fi

# --- vs code ----------------------------------------------------------------

if has code && has bsdtar; then
    vsix=$(mktemp -d)/skyline.vsix
    (cd "$here/vscode" && bsdtar --format zip -cf "$vsix" '[Content_Types].xml' extension.vsixmanifest extension)
    code --install-extension "$vsix" --force >/dev/null || note "VS Code wouldn't take the theme."
    rm -rf "$(dirname "$vsix")"
    if [[ -e $config/Code/User/settings.json ]] && ! grep -q Skyline "$config/Code/User/settings.json"; then
        note "VS Code already had settings, so they're untouched. Pick the Skyline theme with Ctrl+K Ctrl+T."
    fi
    seed "$here/vscode/settings.json" "$config/Code/User/settings.json"
    seed <(echo '{ "password-store": "gnome-libsecret" }') "$HOME/.vscode/argv.json"
fi

# --- spotify ----------------------------------------------------------------

if has spicetify; then
    link "$here/spicetify/skyline" "$config/spicetify/Themes/skyline"
    spotify=$data/spotify-launcher/install/usr/share/spotify
    if [[ -d $spotify && -e $config/spotify/prefs ]]; then
        spicetify config spotify_path "$spotify" prefs_path "$config/spotify/prefs" \
            current_theme skyline color_scheme base inject_css 1 replace_colors 1 >/dev/null
        # first run needs a backup, later runs just reapply
        if ! spicetify apply -n </dev/null >/dev/null 2>&1 && ! spicetify backup apply -n </dev/null >/dev/null 2>&1; then
            note "Spicetify couldn't theme Spotify. Run 'spicetify backup apply' to see why."
        fi
    else
        note "Open Spotify once and log in, then run ./install.sh again to theme it."
    fi
fi

# --- system -----------------------------------------------------------------

fish=$(command -v fish)
if [[ $(getent passwd "$USER" | cut -d: -f7) != "$fish" ]]; then
    sudo usermod --shell "$fish" "$USER"
    note "Your login shell is now fish."
fi

if [[ -d /run/systemd/system ]]; then
    say "Services"
    other=()
    for unit in systemd-networkd dhcpcd iwd connman; do
        if systemctl is-enabled -q "$unit" 2>/dev/null; then other+=("$unit"); fi
    done
    if ((${#other[@]})); then
        note "${other[*]} already runs your network, so NetworkManager was left off. The Wi-Fi icon needs it."
    else
        sudo systemctl enable --now NetworkManager
    fi
    sudo systemctl enable --now bluetooth || true

    dm=$(basename "$(readlink /etc/systemd/system/display-manager.service || true)")
    if [[ $dm != sddm.service ]]; then
        sudo systemctl enable --force sddm
        [[ -z $dm ]] || note "Login screen switched from ${dm%.service} to sddm."
    fi
    sudo systemctl set-default graphical.target >/dev/null
fi

say "Done. Reboot and pick Hyprland at the login screen."
for n in "${notes[@]}"; do echo " - $n"; done
echo " - Keep this folder where it is, your config links into it."
