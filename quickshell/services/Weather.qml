pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var data: null
    readonly property bool ready: now !== null
    readonly property var now: data?.current_condition?.[0] ?? null
    readonly property var today: data?.weather?.[0] ?? null
    readonly property string unit: Prefs.fahrenheit ? "F" : "C"

    readonly property int temp: now ? now[`temp_${unit}`] : 0
    readonly property int high: today ? today[`maxtemp${unit}`] : 0
    readonly property int low: today ? today[`mintemp${unit}`] : 0
    readonly property string description: now?.weatherDesc?.[0]?.value?.trim() ?? ""
    readonly property string place: Prefs.weatherCity || (data?.nearest_area?.[0]?.areaName?.[0]?.value ?? "")
    readonly property string icon: glyph(Number(now?.weatherCode ?? 113))

    readonly property bool night: {
        const sky = today?.astronomy?.[0];
        if (!sky)
            return false;
        const minutes = t => {
            const m = /(\d+):(\d+) (AM|PM)/.exec(t ?? "");
            return m ? (m[1] % 12 + (m[3] === "PM" ? 12 : 0)) * 60 + Number(m[2]) : -1;
        };
        const d = clock.date;
        const nowMin = d.getHours() * 60 + d.getMinutes();
        return nowMin < minutes(sky.sunrise) || nowMin > minutes(sky.sunset);
    }

    // wttr.in uses the old WorldWeatherOnline codes
    function glyph(code: int): string {
        if (code === 113)
            return night ? "moon" : "sun";
        if (code === 116)
            return "partly";
        if ([119, 122].includes(code))
            return "cloud";
        if ([143, 248, 260].includes(code))
            return "fog";
        if ([200, 386, 389, 392, 395].includes(code))
            return "storm";
        if ([179, 227, 230, 323, 326, 329, 332, 335, 338, 368, 371].includes(code))
            return "snow";
        return "rain";
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Timer {
        running: true
        repeat: true
        triggeredOnStart: true
        // retry soon after a failure, otherwise every half hour
        interval: root.ready ? 30 * 60 * 1000 : 2 * 60 * 1000
        onTriggered: fetch.running = true
    }

    Process {
        id: fetch
        command: ["curl", "-fsS", "--max-time", "15", `https://wttr.in/${encodeURIComponent(Prefs.weatherCity)}?format=j1`]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.data = JSON.parse(text);
                } catch (e) {}
            }
        }
    }
}
