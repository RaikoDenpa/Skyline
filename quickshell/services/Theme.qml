pragma Singleton

import QtQuick
import Quickshell

// Picked from the wallpaper: plum shadows, pink signs, the blue jacket
Singleton {
    readonly property color base: "#1f1c2b"
    readonly property color overlay: "#37334a"
    readonly property color dark: "#443f5a"
    readonly property color dim: "#595475"
    readonly property color muted: "#7d7796"
    readonly property color subtle: "#a59fbd"
    readonly property color text: "#e4e0f6"
    readonly property color iris: "#c3a2f2"
    readonly property color sky: "#79b5f5"
    readonly property color pink: "#f0a8d8"
    readonly property color love: "#f2688f"

    // false shows each app's own icon in the launcher
    readonly property bool appGlyphs: true

    readonly property string sans: "IBM Plex Sans"

    // keep in step with hypr/look.lua
    readonly property int gap: 8
    readonly property int border: 2
    readonly property int barWidth: 44
}
