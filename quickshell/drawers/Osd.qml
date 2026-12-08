import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root

    property string kind: "volume"
    property bool armed: false
    readonly property bool volume: kind === "volume"
    readonly property real value: volume ? Audio.volume : Backlight.value

    function flash(what: string): void {
        if (!armed || Ui.open === "panel")
            return;
        kind = what;
        visible = true;
        linger.restart();
    }

    screen: Ui.focusedScreen
    visible: false
    anchors.bottom: true
    margins.bottom: 64
    implicitWidth: 300
    implicitHeight: 46
    exclusionMode: ExclusionMode.Ignore
    color: Theme.base
    mask: Region {}
    WlrLayershell.namespace: "skyline:osd"
    WlrLayershell.layer: WlrLayer.Overlay

    // values settling at startup aren't worth announcing
    Timer {
        running: true
        interval: 2000
        onTriggered: root.armed = true
    }

    Timer {
        id: linger
        interval: 1200
        onTriggered: root.visible = false
    }

    Connections {
        target: Audio
        function onVolumeChanged(): void { root.flash("volume"); }
        function onMutedChanged(): void { root.flash("volume"); }
    }

    Connections {
        target: Backlight
        function onValueChanged(): void { root.flash("backlight"); }
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border { width: Theme.border; color: Theme.overlay }
    }

    Icon {
        id: icon
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        name: !root.volume ? "sun" : Audio.muted ? "mute" : "volume"
        color: Theme.text
    }

    Meter {
        anchors { left: icon.right; leftMargin: 12; right: number.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
        interactive: false
        value: root.value
        color: !root.volume ? Theme.sky : Audio.muted ? Theme.dim : Theme.iris
    }

    Label {
        id: number
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        width: 30
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.value * 100)
        font { weight: Font.Medium; features: ({ tnum: 1 }) }
    }
}
