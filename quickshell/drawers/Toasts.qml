import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    screen: Ui.focusedScreen
    visible: Notifs.toasts.length > 0
    anchors { top: true; right: true }
    margins { top: Theme.gap; right: Theme.gap }
    implicitWidth: 340
    implicitHeight: Math.max(1, stack.implicitHeight)
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "skyline:notify"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: stack
        width: parent.width
        spacing: Theme.gap

        Repeater {
            // diffed, so a new toast doesn't restart everyone else's timer
            model: ScriptModel {
                values: Notifs.toasts
            }

            Rectangle {
                id: toast

                required property Notification modelData
                readonly property bool critical: modelData?.urgency === NotificationUrgency.Critical
                readonly property string picture: modelData?.image ?? ""
                readonly property var buttons: modelData?.actions.filter(a => a.identifier !== "default") ?? []

                width: stack.width
                height: column.implicitHeight + 28
                color: Theme.base
                border { width: Theme.border; color: critical ? Theme.love : Theme.overlay }

                Timer {
                    running: !toast.critical && !hover.hovered
                    interval: 6000
                    onTriggered: Notifs.hide(toast.modelData)
                }

                HoverHandler {
                    id: hover
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: e => {
                        const open = toast.modelData.actions.find(a => a.identifier === "default");
                        if (e.button === Qt.LeftButton && open)
                            open.invoke();
                        else
                            toast.modelData.dismiss();
                    }
                }

                Image {
                    id: art
                    x: 14
                    y: 14
                    width: 44
                    height: 44
                    visible: toast.picture !== ""
                    source: toast.picture
                    sourceSize: Qt.size(88, 88)
                    fillMode: Image.PreserveAspectCrop
                }

                Column {
                    id: column
                    anchors { left: art.visible ? art.right : parent.left; right: parent.right; top: parent.top; margins: 14 }
                    spacing: 10

                    NotificationText {
                        width: parent.width
                        notification: toast.modelData
                    }

                    Row {
                        visible: toast.buttons.length > 0
                        spacing: 18

                        Repeater {
                            model: toast.buttons

                            Label {
                                id: action

                                required property NotificationAction modelData
                                text: modelData.text
                                color: area.containsMouse ? Theme.text : Theme.iris
                                font.weight: Font.Medium

                                MouseArea {
                                    id: area
                                    anchors.fill: parent
                                    anchors.margins: -5
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: action.modelData.invoke()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
