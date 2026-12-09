import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root

    required property ShellScreen modelData

    screen: modelData
    anchors { left: true; top: true; bottom: true }
    implicitWidth: Theme.barWidth
    color: Theme.base
    WlrLayershell.namespace: "skyline:bar"

    IdleInhibitor {
        window: root
        enabled: Ui.caffeine
    }

    Component.onCompleted: Ui.bars = [...Ui.bars, root]
    Component.onDestruction: Ui.bars = Ui.bars.filter(b => b !== root)

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.close()
    }

    Workspaces {
        anchors { top: parent.top; topMargin: 14; horizontalCenter: parent.horizontalCenter }
        screen: root.screen
    }

    Column {
        anchors { bottom: parent.bottom; bottomMargin: 12; horizontalCenter: parent.horizontalCenter }
        spacing: 16

        Playing {
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Tray {
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Status {
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Clock {
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
