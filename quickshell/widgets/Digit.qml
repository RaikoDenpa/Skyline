import QtQuick
import QtQuick.Shapes

// 10x18, same tubing as Icon
Shape {
    id: root

    property int value
    property color color
    property real stroke: 2

    readonly property var paths: [
        "M3 1 H7 L9 3 V15 L7 17 H3 L1 15 V3 Z",
        "M3 3.5 L6 1 V17",
        "M1 3 L3 1 H7 L9 3 V7 L1 15 V17 H9",
        "M1 3 L3 1 H7 L9 3 V7 L7 9 H4 M7 9 L9 11 V15 L7 17 H3 L1 15",
        "M7 17 V1 L1 11 V12.5 H9",
        "M9 1 H1 V8 H7 L9 10 V15 L7 17 H3 L1 15",
        "M8 1 H4 L1 5 V15 L3 17 H7 L9 15 V11 L7 9 H1",
        "M1 1 H9 V3 L4 17",
        "M3 1 H7 L9 3 V7 L7 9 H3 L1 7 V3 Z M3 9 L1 11 V15 L3 17 H7 L9 15 V11 L7 9",
        "M2 17 H6 L9 13 V3 L7 1 H3 L1 3 V7 L3 9 H9"
    ]

    width: 10
    height: 18
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: root.stroke
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: root.paths[root.value] }
    }
}
