pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var players: Mpris.players.values
    // whatever is playing, else Spotify, else anything
    readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? players.find(p => p.identity.toLowerCase().includes("spotify")) ?? players[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property real progress: length > 0 ? Math.min(1, player.position / length) : 0

    readonly property string artUrl: player?.trackArtUrl ?? ""
    property string art: ""
    property string pending: ""

    // brightest colour in the cover, eased into the palette
    readonly property color accent: {
        const colours = quantizer.colors;
        if (!art || colours.length === 0)
            return Theme.iris;
        const best = colours.reduce((a, b) => score(b) > score(a) ? b : a);
        if (best.hslSaturation < 0.2)
            return Theme.iris;
        return Qt.hsla(best.hslHue, Math.max(0.55, best.hslSaturation), 0.76, 1);
    }

    function score(c: color): real {
        return c.hslSaturation * (1 - Math.abs(c.hslLightness - 0.55));
    }

    function time(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }

    function seek(fraction: real): void {
        if (player?.canSeek && player.positionSupported && length > 0)
            player.position = fraction * length;
    }

    // ColorQuantizer only reads local files, and Spotify hands out https links
    onArtUrlChanged: {
        fetcher.running = false;
        if (!artUrl) {
            art = "";
        } else if (artUrl.startsWith("file://")) {
            art = decodeURIComponent(artUrl.slice(7));
        } else {
            art = "";
            pending = `${Quickshell.cacheDir}/art/${Qt.md5(artUrl)}`;
            fetcher.command = ["sh", "-c", 'mkdir -p "${1%/*}" && { [ -s "$1" ] || { curl -fsSL --max-time 15 -o "$1.part" "$2" && mv "$1.part" "$1"; }; }', "sh", pending, artUrl];
            fetcher.running = true;
        }
    }

    Process {
        id: fetcher
        onExited: code => {
            if (code === 0)
                root.art = root.pending;
        }
    }

    ColorQuantizer {
        id: quantizer
        source: root.art ? `file://${root.art}` : ""
        depth: 3
        rescaleSize: 64
    }

    // position only updates when asked
    Timer {
        running: root.playing
        interval: 1000
        repeat: true
        onTriggered: root.player?.positionChanged()
    }
}
