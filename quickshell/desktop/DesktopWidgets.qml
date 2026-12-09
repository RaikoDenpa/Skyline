import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services
import qs.widgets

// sits under the windows and only shows on an empty workspace
PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var workspace: Hyprland.monitorFor(screen)?.activeWorkspace ?? null
    readonly property bool shown: Prefs.desktopWidgets && workspace !== null && workspace.toplevels.values.length === 0

    screen: modelData
    visible: stack.opacity > 0
    anchors { right: true; bottom: true }
    margins { right: 28; bottom: 28 }
    implicitWidth: stack.width
    implicitHeight: stack.implicitHeight
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "skyline:widgets"
    WlrLayershell.layer: WlrLayer.Bottom

    Column {
        id: stack

        width: 360
        spacing: Theme.gap
        opacity: root.shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }

        Card {
            ClockCard {}
        }

        Card {
            visible: Media.player !== null
            MediaCard {}
        }

        Card {
            StatsCard {
                live: root.shown
            }
        }
    }
}
