import QtQuick
import qs.services

// four bars of the visualizer, opens the dashboard
MouseArea {
    id: root

    readonly property list<int> picks: [2, 7, 12, 18]

    visible: Media.playing
    implicitWidth: 20
    implicitHeight: 16
    cursorShape: Qt.PointingHandCursor
    onClicked: Ui.toggle("dashboard")

    Row {
        anchors.bottom: parent.bottom
        spacing: 2

        Repeater {
            model: root.picks

            Rectangle {
                required property int modelData
                anchors.bottom: parent.bottom
                width: 3.5
                height: Math.max(2, (Cava.bars[modelData] ?? 0.3) * root.height)
                color: Theme.iris

                Behavior on height {
                    NumberAnimation { duration: 80 }
                }
            }
        }
    }
}
