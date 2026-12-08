import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.services

Column {
    spacing: 10
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        MouseArea {
            id: entry

            required property SystemTrayItem modelData

            implicitWidth: 18
            implicitHeight: 18
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: e => {
                if (e.button === Qt.MiddleButton)
                    modelData.secondaryActivate();
                else if (modelData.hasMenu && (e.button === Qt.RightButton || modelData.onlyMenu))
                    Ui.showTray(modelData);
                else
                    modelData.activate();
            }
            onWheel: e => modelData.scroll(e.angleDelta.y, false)

            IconImage {
                anchors.fill: parent
                source: entry.modelData.icon
            }
        }
    }
}
