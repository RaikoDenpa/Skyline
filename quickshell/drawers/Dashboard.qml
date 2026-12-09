import QtQuick
import qs.services
import qs.widgets

Drawer {
    id: root

    name: "dashboard"
    padding: 20
    anchors { left: true; top: true }
    implicitWidth: 404
    implicitHeight: content.implicitHeight + 2 * padding

    component Toggle: MouseArea {
        id: toggle

        property string icon
        property string text
        property bool on

        width: (content.width - Theme.gap) / 2
        height: 42
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        Rectangle {
            anchors.fill: parent
            color: toggle.on ? Theme.overlay : "transparent"
            border { width: 1; color: toggle.on ? Theme.iris : toggle.containsMouse ? Theme.dim : Theme.overlay }
        }

        Icon {
            id: glyph
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            name: toggle.icon
            color: toggle.on ? Theme.iris : Theme.muted
            accent: toggle.on ? Theme.sky : Theme.muted
        }

        Label {
            anchors { left: glyph.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
            text: toggle.text
            color: toggle.on ? Theme.text : Theme.subtle
            font.pixelSize: 13
        }
    }

    Column {
        id: content
        width: parent.width
        spacing: 18

        ClockCard {}

        Rule {}

        MediaCard {
            visible: Media.player !== null
        }

        Rule {
            visible: Media.player !== null
        }

        StatsCard {
            live: root.visible
        }

        Rule {}

        Row {
            spacing: Theme.gap

            Toggle {
                icon: "dnd"
                text: "Do not disturb"
                on: Ui.dnd
                onClicked: Ui.dnd = !Ui.dnd
            }

            Toggle {
                icon: "coffee"
                text: "Stay awake"
                on: Ui.caffeine
                onClicked: Ui.caffeine = !Ui.caffeine
            }
        }
    }
}
