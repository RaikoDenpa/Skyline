import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.widgets

Drawer {
    id: root

    readonly property var actions: [
        { key: "L", icon: "lock", label: "Lock", run: () => Quickshell.execDetached(["sh", "-c", "exec ~/.config/hypr/lock.sh"]) },
        { key: "S", icon: "moon", label: "Suspend", run: () => Quickshell.execDetached(["systemctl", "suspend"]) },
        { key: "E", icon: "exit", label: "Log out", run: () => Hyprland.dispatch("hl.dsp.exit()") },
        { key: "R", icon: "reboot", label: "Restart", run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { key: "P", icon: "power", label: "Power off", run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
    ]
    property int current: 0

    function trigger(action: var): void {
        Ui.close();
        action.run();
    }

    name: "session"
    padding: Theme.border
    anchors { left: true; bottom: true }
    implicitWidth: 220
    implicitHeight: rows.implicitHeight + 2 * padding
    onOpened: current = 0

    body.Keys.onPressed: e => {
        const n = actions.length;
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab)
            current = (current + 1) % n;
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab)
            current = (current + n - 1) % n;
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            trigger(actions[current]);
        else {
            const match = actions.find(a => a.key === e.text.toUpperCase());
            if (!match || e.isAutoRepeat)
                return;
            trigger(match);
        }
        e.accepted = true;
    }

    Column {
        id: rows
        width: parent.width

        Repeater {
            model: root.actions

            MouseArea {
                id: row

                required property int index
                required property var modelData
                readonly property bool current: root.current === index

                width: rows.width
                height: 44
                hoverEnabled: true
                onEntered: root.current = index
                onClicked: root.trigger(modelData)

                Rectangle {
                    anchors.fill: parent
                    color: Theme.overlay
                    visible: row.current
                }

                Icon {
                    id: icon
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    name: row.modelData.icon
                    color: row.current ? Theme.iris : Theme.muted
                    accent: row.current ? Theme.sky : Theme.muted
                }

                Label {
                    anchors { left: icon.right; leftMargin: 14; verticalCenter: parent.verticalCenter }
                    text: row.modelData.label
                    color: row.current ? Theme.text : Theme.subtle
                }

                Label {
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    text: row.modelData.key
                    color: Theme.muted
                    font.pixelSize: 12
                }
            }
        }
    }
}
