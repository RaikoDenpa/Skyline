import QtQuick
import Quickshell
import qs.services
import qs.widgets

Drawer {
    id: root

    property var path: []
    readonly property var handle: path.length ? path[path.length - 1] : Ui.trayItem?.menu ?? null

    name: "tray"
    padding: Theme.border
    anchors { left: true; bottom: true }
    implicitWidth: 240
    implicitHeight: Math.max(36, rows.implicitHeight) + 2 * padding
    onOpened: path = []

    component Entry: MouseArea {
        id: entry

        property string text
        property string mark

        width: rows.width
        height: 34
        hoverEnabled: true

        Rectangle {
            anchors.fill: parent
            color: Theme.overlay
            visible: entry.containsMouse && entry.enabled
        }

        Label {
            anchors { left: parent.left; right: mark.left; margins: 14; verticalCenter: parent.verticalCenter }
            text: entry.text
            color: entry.enabled ? Theme.text : Theme.muted
        }

        Label {
            id: mark
            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            text: entry.mark
            color: Theme.iris
        }
    }

    QsMenuOpener {
        id: opener
        menu: root.handle
    }

    Column {
        id: rows
        width: parent.width

        Entry {
            visible: root.path.length > 0
            text: "Back"
            mark: "‹"
            onClicked: root.path = root.path.slice(0, -1)
        }

        Repeater {
            model: opener.children

            Loader {
                id: slot

                required property QsMenuEntry modelData
                sourceComponent: modelData.isSeparator ? line : item

                Component {
                    id: line

                    Item {
                        width: rows.width
                        height: 9

                        Rectangle {
                            y: 4
                            width: parent.width
                            height: 1
                            color: Theme.overlay
                        }
                    }
                }

                Component {
                    id: item

                    Entry {
                        enabled: slot.modelData.enabled
                        text: slot.modelData.text
                        mark: slot.modelData.hasChildren ? "›" : slot.modelData.checkState === Qt.Checked ? "•" : ""
                        onClicked: {
                            if (slot.modelData.hasChildren) {
                                root.path = [...root.path, slot.modelData];
                                return;
                            }
                            slot.modelData.triggered();
                            Ui.close();
                        }
                    }
                }
            }
        }
    }
}
