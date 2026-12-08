import QtQuick
import qs.services

MouseArea {
    id: root

    property string icon
    property color color: Theme.subtle

    implicitWidth: 28
    implicitHeight: 28
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Icon {
        anchors.centerIn: parent
        name: root.icon
        accent: color
        color: !root.enabled ? Theme.dark : root.containsMouse ? Theme.text : root.color
    }
}
