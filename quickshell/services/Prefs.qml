pragma Singleton

import QtQuick
import Quickshell

// the knobs worth turning
Singleton {
    // empty guesses from your IP, otherwise a city name like "Osaka"
    readonly property string weatherCity: ""
    readonly property bool fahrenheit: Qt.locale().measurementSystem === Locale.ImperialUSSystem

    // clock, music and stats on empty workspaces
    readonly property bool desktopWidgets: true
    readonly property bool visualizer: true
}
