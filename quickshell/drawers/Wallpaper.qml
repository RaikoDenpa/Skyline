import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

PanelWindow {
    required property ShellScreen modelData

    screen: modelData
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.base
    WlrLayershell.namespace: "skyline:wallpaper"
    WlrLayershell.layer: WlrLayer.Background

    Image {
        anchors.fill: parent
        source: `file://${Quickshell.env("HOME")}/.local/share/skyline/wallpaper.png`
        sourceSize: Qt.size(parent.width * Screen.devicePixelRatio, parent.height * Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
