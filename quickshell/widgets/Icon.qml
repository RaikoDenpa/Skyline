import QtQuick
import QtQuick.Shapes
import qs.services

// Neon signs: two tubes on a 24px grid, [body, accent]
Item {
    id: root

    property string name
    property color color: Theme.subtle
    property color accent: Theme.sky
    property int size: 20

    readonly property var tubes: glyphs[name] ?? glyphs.app

    readonly property var glyphs: ({
        volume:   ["M4 9.5 V14.5 H7.5 L12 18.5 V5.5 L7.5 9.5 Z", "M15.5 9.5 A4 4 0 0 1 15.5 14.5 M18.5 7 A8 8 0 0 1 18.5 17"],
        mute:     ["M4 9.5 V14.5 H7.5 L12 18.5 V5.5 L7.5 9.5 Z", "M16 9.5 L21 14.5 M21 9.5 L16 14.5"],
        sun:      ["M12 8 A4 4 0 1 0 12 16 A4 4 0 1 0 12 8 Z", "M12 2.5 V4.5 M12 19.5 V21.5 M2.5 12 H4.5 M19.5 12 H21.5 M5.3 5.3 L6.7 6.7 M17.3 17.3 L18.7 18.7 M5.3 18.7 L6.7 17.3 M17.3 6.7 L18.7 5.3"],
        bell:     ["M6 16.5 V11 A6 6 0 0 1 18 11 V16.5 L19.5 18 H4.5 Z", "M10.5 21 H13.5"],
        wired:    ["M5 4 H19 V13 H15 V16 H9 V13 H5 Z", "M12 16 V21 M9 7 V9 M12 7 V9 M15 7 V9"],
        offline:  ["M3 9.5 A13 13 0 0 1 21 9.5 M6.3 13 A8.2 8.2 0 0 1 17.7 13 M9.5 16.3 A3.6 3.6 0 0 1 14.5 16.3", "M4.5 20 L19.5 4"],
        wifi1:    ["M9.5 16.3 A3.6 3.6 0 0 1 14.5 16.3", "M11.5 19.8 H12.5"],
        wifi2:    ["M6.3 13 A8.2 8.2 0 0 1 17.7 13 M9.5 16.3 A3.6 3.6 0 0 1 14.5 16.3", "M11.5 19.8 H12.5"],
        wifi3:    ["M3 9.5 A13 13 0 0 1 21 9.5 M6.3 13 A8.2 8.2 0 0 1 17.7 13 M9.5 16.3 A3.6 3.6 0 0 1 14.5 16.3", "M11.5 19.8 H12.5"],
        battery:  ["M7 5 H17 V21.5 H7 Z M10.5 2.5 H13.5", ""],
        charging: ["M7 5 H17 V21.5 H7 Z M10.5 2.5 H13.5", "M13 8.5 L10 13.5 H14 L11 18.5"],

        search:   ["M10.5 4 A6.5 6.5 0 1 0 10.5 17 A6.5 6.5 0 1 0 10.5 4 Z", "M15.5 15.5 L20.5 20.5"],
        lock:     ["M5 10.5 H19 V20.5 H5 Z M8 10.5 V7.5 A4 4 0 0 1 16 7.5 V10.5", "M12 14 V17"],
        moon:     ["M19.5 14.5 A8 8 0 1 1 9.5 4.5 A6.5 6.5 0 0 0 19.5 14.5 Z", "M17 3.5 V7.5 M15 5.5 H19"],
        exit:     ["M13 4 H5 V20 H13", "M10 12 H21 M17.5 8.5 L21 12 L17.5 15.5"],
        reboot:   ["M19.5 13 A7.5 7.5 0 1 1 17.3 6.7 L19.3 8.7", "M19.5 4 V9 H14.5"],
        power:    ["M7 6.5 A8 8 0 1 0 17 6.5", "M12 3 V11"],
        play:     ["M7 4.5 L19 12 L7 19.5 Z", ""],
        pause:    ["M8 5 V19 M16 5 V19", ""],
        next:     ["M5 5 L15 12 L5 19 Z", "M19 5 V19"],
        prev:     ["M19 5 L9 12 L19 19 Z", "M5 5 V19"],

        terminal: ["M3.5 5 H20.5 V19 H3.5 Z", "M7 9 L10 12 L7 15 M12.5 15 H16.5"],
        web:      ["M12 3.5 A8.5 8.5 0 1 0 12 20.5 A8.5 8.5 0 1 0 12 3.5 Z", "M3.5 12 H20.5 M12 3.5 C7 8.5 7 15.5 12 20.5 C17 15.5 17 8.5 12 3.5"],
        files:    ["M3.5 19 V5.5 H9.5 L11.5 8 H20.5 V19 Z", "M7 12.5 H17"],
        music:    ["M9 17.5 V6 L19 4 V15.5", "M6.5 15 A2.5 2.5 0 1 0 6.5 20 A2.5 2.5 0 1 0 6.5 15 Z M16.5 13 A2.5 2.5 0 1 0 16.5 18 A2.5 2.5 0 1 0 16.5 13 Z"],
        video:    ["M3.5 6 H20.5 V18 H3.5 Z", "M10 9.5 L14.5 12 L10 14.5 Z"],
        image:    ["M3.5 5 H20.5 V19 H3.5 Z", "M4 16.5 L9 11 L13 15 L15.5 12.5 L20 17 M15.5 8.5 H16.5"],
        game:     ["M7.5 7 H16.5 A5 5 0 0 1 21.5 12 C21.5 18 18 18.5 16 15.5 H8 C6 18.5 2.5 18 2.5 12 A5 5 0 0 1 7.5 7 Z", "M8 9.5 V13.5 M6 11.5 H10 M15 12.5 H15.5 M17.5 10.5 H18"],
        chat:     ["M4 5 H20 V16 H11 L6.5 20 V16 H4 Z", "M8 9 H16 M8 12.2 H13"],
        code:     ["M8 7 L3 12 L8 17 M16 7 L21 12 L16 17", "M13.5 5 L10.5 19"],
        text:     ["M6 3.5 H14 L18 7.5 V20.5 H6 Z", "M9 12 H15 M9 15.5 H15"],
        settings: ["M4 7 H12 M17 7 H20 M4 17 H7 M12 17 H20", "M14.5 4.5 A2.5 2.5 0 1 0 14.5 9.5 A2.5 2.5 0 1 0 14.5 4.5 Z M9.5 14.5 A2.5 2.5 0 1 0 9.5 19.5 A2.5 2.5 0 1 0 9.5 14.5 Z"],
        cloud:    ["M7 18.5 H17.5 A4 4 0 0 0 17.5 10.5 A5.5 5.5 0 0 0 7 9.5 A4.5 4.5 0 0 0 7 18.5 Z", ""],
        partly:   ["M9 19.5 H18 A3.5 3.5 0 0 0 18 12.5 A4.5 4.5 0 0 0 9.5 11.5 A4 4 0 0 0 9 19.5 Z", "M8.5 3 V4.5 M3 9 H4.5 M4.6 5.1 L5.6 6.1 M12.4 5.1 L11.4 6.1 M5.2 11.8 A4 4 0 0 1 12 7.4"],
        rain:     ["M7 14.5 H17.5 A3.75 3.75 0 0 0 17.5 7 A5 5 0 0 0 7.5 6.5 A4 4 0 0 0 7 14.5 Z", "M8.5 17 L7.5 20 M12.5 17 L11.5 20 M16.5 17 L15.5 20"],
        snow:     ["M7 14.5 H17.5 A3.75 3.75 0 0 0 17.5 7 A5 5 0 0 0 7.5 6.5 A4 4 0 0 0 7 14.5 Z", "M8 18 H8.5 M12 17.5 H12.5 M16 18 H16.5 M10 21 H10.5 M14 21 H14.5"],
        storm:    ["M7 14.5 H17.5 A3.75 3.75 0 0 0 17.5 7 A5 5 0 0 0 7.5 6.5 A4 4 0 0 0 7 14.5 Z", "M13 15.5 L10.5 19 H13.5 L11.5 22.5"],
        fog:      ["M4 8 H20 M4 12 H20", "M6 16 H18 M8 20 H16"],
        cpu:      ["M6.5 6.5 H17.5 V17.5 H6.5 Z", "M9.5 3 V6.5 M14.5 3 V6.5 M9.5 17.5 V21 M14.5 17.5 V21 M3 9.5 H6.5 M3 14.5 H6.5 M17.5 9.5 H21 M17.5 14.5 H21 M10 10 H14 V14 H10 Z"],
        memory:   ["M3 7.5 H21 V16.5 H3 Z", "M6.5 10.5 V13.5 M10 10.5 V13.5 M14 10.5 V13.5 M17.5 10.5 V13.5 M6 16.5 V19.5 M18 16.5 V19.5"],
        temp:     ["M10 14.5 V5 A2 2 0 0 1 14 5 V14.5 A4 4 0 1 1 10 14.5 Z", "M12 9 V17"],
        disk:     ["M3.5 13 L6 5 H18 L20.5 13 V19 H3.5 Z M3.5 13 H20.5", "M16.5 16 H17.5"],
        dnd:      ["M6 16.5 V11 A6 6 0 0 1 18 11 V16.5 L19.5 18 H4.5 Z", "M4 4 L20 20"],
        coffee:   ["M4.5 9 H16.5 V15 A4.5 4.5 0 0 1 12 19.5 H9 A4.5 4.5 0 0 1 4.5 15 Z M16.5 10.5 H18 A2.5 2.5 0 0 1 18 15.5 H16.5", "M8 3.5 C7 5 9 5.5 8 7 M12.5 3.5 C11.5 5 13.5 5.5 12.5 7"],
        app:      ["M4.5 4.5 H10.5 V10.5 H4.5 Z M13.5 13.5 H19.5 V19.5 H13.5 Z M4.5 13.5 H10.5 V19.5 H4.5 Z", "M16.5 4.5 V10.5 M13.5 7.5 H19.5"]
    })

    implicitWidth: size
    implicitHeight: size

    component Tube: ShapePath {
        strokeWidth: 1.9
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
    }

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        Tube {
            strokeColor: root.color
            PathSvg { path: root.tubes[0] }
        }

        Tube {
            strokeColor: root.accent
            PathSvg { path: root.tubes[1] }
        }
    }
}
