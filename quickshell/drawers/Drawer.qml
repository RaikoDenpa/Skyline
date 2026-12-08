import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services

// Looks like one more tiled window: same gap, same border.
PanelWindow {
    id: root

    required property string name
    property int padding: 16
    // lets a drawer shrink without resizing its surface
    property real frameHeight: height
    default property alias content: body.data
    readonly property alias body: body
    signal opened

    screen: Ui.screen
    visible: Ui.open === name && Ui.screen !== null
    color: "transparent"
    mask: Region { item: frame }
    margins { left: Theme.gap; top: Theme.gap; bottom: Theme.gap }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.namespace: "skyline:drawer"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    onVisibleChanged: if (visible) {
        body.forceActiveFocus();
        opened();
    }

    HyprlandFocusGrab {
        active: root.visible
        windows: [root, ...Ui.bars]
        onCleared: Ui.close()
    }

    Rectangle {
        id: frame
        width: root.width
        height: root.frameHeight
        color: Theme.base
        border { width: Theme.border; color: Theme.iris }
    }

    FocusScope {
        id: body
        anchors.fill: frame
        anchors.margins: root.padding
        focus: true
        Keys.onEscapePressed: Ui.close()
    }
}
