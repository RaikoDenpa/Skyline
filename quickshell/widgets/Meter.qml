import QtQuick
import qs.services

Item {
    id: root

    property real value: 0
    readonly property int pitch: 10
    readonly property int cells: Math.max(0, Math.floor((width + 2) / pitch))
    property color color: Theme.iris
    property bool interactive: true
    signal moved(real value)

    readonly property int lit: value > 0 ? Math.max(1, Math.round(value * cells)) : 0

    implicitHeight: 10

    Repeater {
        model: root.cells

        Rectangle {
            required property int index
            x: index * root.pitch
            width: root.pitch - 2
            height: root.height
            color: index < root.lit ? root.color : Theme.overlay
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -6
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor

        function pick(x: real): void {
            root.moved(Math.max(0, Math.min(1, (x - 6) / (root.pitch * root.cells))));
        }

        onPressed: e => pick(e.x)
        onPositionChanged: e => pick(e.x)
        onWheel: e => root.moved(root.value + Math.sign(e.angleDelta.y) * 0.05)
    }
}
