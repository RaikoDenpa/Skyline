pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string device: ""
    readonly property bool available: device !== "" && max > 0
    readonly property int max: parseInt(maxFile.text()) || 0
    readonly property int raw: parseInt(rawFile.text()) || 0
    // same curve as the brightnessctl -e4 binds
    readonly property real value: max > 0 ? Math.pow(raw / max, 0.25) : 0

    function set(v: real): void {
        const pct = Math.round(Math.max(0.05, Math.min(1, v)) * 100);
        Quickshell.execDetached(["brightnessctl", "-q", "-e4", "-n2", "set", `${pct}%`]);
    }

    Process {
        running: true
        command: ["sh", "-c", "ls -d /sys/class/backlight/* 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: root.device = text.trim()
        }
    }

    FileView {
        id: maxFile
        path: root.device ? `${root.device}/max_brightness` : ""
    }

    FileView {
        id: rawFile
        path: root.device ? `${root.device}/brightness` : ""
        watchChanges: true
        onFileChanged: reload()
    }
}
