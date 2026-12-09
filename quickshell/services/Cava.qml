pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property list<real> bars: []

    readonly property bool wanted: Prefs.visualizer && Media.playing

    onWantedChanged: cava.running = wanted

    Process {
        id: cava
        command: ["cava", "-p", `${Quickshell.shellDir}/cava.conf`]
        stdout: SplitParser {
            onRead: line => root.bars = line.split(";").filter(v => v !== "").map(v => v / 100)
        }
        onExited: {
            root.bars = [];
            // the sound server restarting takes cava down with it
            if (root.wanted)
                retry.start();
        }
    }

    Timer {
        id: retry
        interval: 3000
        onTriggered: cava.running = root.wanted
    }
}
