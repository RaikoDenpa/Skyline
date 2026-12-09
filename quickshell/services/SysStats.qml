pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// only polls while something on screen shows it
Singleton {
    id: root

    property int users: 0
    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 1
    readonly property real mem: memUsed / memTotal
    property real temp: -1
    property real diskUsed: 0
    property real diskTotal: 1
    readonly property real disk: diskUsed / diskTotal
    property var last: null

    function gib(kib: real): string {
        return (kib / 1048576).toFixed(1);
    }

    Timer {
        running: root.users > 0
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }

    Process {
        id: poll
        command: ["sh", "-c", `
            head -n1 /proc/stat
            grep -E '^(MemTotal|MemAvailable):' /proc/meminfo
            for h in /sys/class/hwmon/hwmon*; do
                case $(cat "$h/name" 2>/dev/null) in
                    k10temp|coretemp|zenpower|cpu_thermal|acpitz) echo "temp $(cat "$h/temp1_input")"; break ;;
                esac
            done
            df -Pk / | tail -n1 | awk '{ print "disk", $3, $2 }'
        `]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.trim().split("\n")) {
                    const f = line.trim().split(/\s+/);
                    if (f[0] === "cpu") {
                        const n = f.slice(1, 9).map(Number);
                        const total = n.reduce((a, b) => a + b, 0);
                        const idle = n[3] + n[4];
                        if (root.last && total > root.last.total)
                            root.cpu = 1 - (idle - root.last.idle) / (total - root.last.total);
                        root.last = { total, idle };
                    } else if (f[0] === "MemTotal:") {
                        root.memTotal = Number(f[1]);
                    } else if (f[0] === "MemAvailable:") {
                        root.memUsed = root.memTotal - Number(f[1]);
                    } else if (f[0] === "temp") {
                        root.temp = Number(f[1]) / 1000;
                    } else if (f[0] === "disk") {
                        root.diskUsed = Number(f[1]);
                        root.diskTotal = Number(f[2]);
                    }
                }
            }
        }
    }
}
