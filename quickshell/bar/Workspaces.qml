import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services

// Each workspace is a floor with six windows. One lights up per open app.
Column {
    id: root

    required property ShellScreen screen

    readonly property int activeId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 1
    // since 0.57 only numbered workspaces have a usable id
    readonly property var numbered: Hyprland.workspaces.values.filter(w => w.id > 0)
    readonly property int floors: Math.max(5, activeId, ...numbered.map(w => w.id))

    Repeater {
        model: root.floors

        MouseArea {
            id: floor

            required property int index
            readonly property int wsId: index + 1
            readonly property var workspace: root.numbered.find(w => w.id === wsId) ?? null
            readonly property int apps: workspace?.toplevels.values.length ?? 0
            readonly property bool active: root.activeId === wsId

            width: Theme.barWidth
            height: 26
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${wsId} })`)
            onWheel: e => Hyprland.dispatch(`hl.dsp.focus({ workspace = "e${e.angleDelta.y > 0 ? "-" : "+"}1" })`)

            Rectangle {
                width: 3
                height: 14
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.iris
                visible: floor.active
            }

            Grid {
                anchors.centerIn: parent
                columns: 3
                spacing: 2

                Repeater {
                    model: 6

                    Rectangle {
                        required property int index
                        width: 6
                        height: 6
                        color: {
                            if (index < floor.apps)
                                return floor.workspace.urgent ? Theme.love : floor.active ? Theme.iris : Theme.pink;
                            return floor.active || floor.containsMouse ? Theme.dim : Theme.overlay;
                        }
                    }
                }
            }
        }
    }
}
