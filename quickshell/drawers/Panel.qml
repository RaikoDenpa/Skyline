import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.services
import qs.widgets

Drawer {
    id: root

    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    name: "panel"
    padding: 18
    anchors { left: true; bottom: true }
    implicitWidth: 316
    implicitHeight: content.implicitHeight + 2 * padding
    onOpened: calendar.offset = 0

    component Rule: Rectangle {
        width: content.width
        height: 1
        color: Theme.overlay
    }

    component Slider: Item {
        id: slider

        property string icon
        property alias value: meter.value
        property alias color: meter.color
        signal moved(real value)
        signal iconClicked

        width: content.width
        height: 20

        Icon {
            id: glyph
            name: slider.icon

            MouseArea {
                anchors.fill: parent
                onClicked: slider.iconClicked()
            }
        }

        Meter {
            id: meter
            anchors { left: glyph.right; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter }
            onMoved: v => slider.moved(v)
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    Column {
        id: content
        width: parent.width
        spacing: 16

        Column {
            width: parent.width
            visible: Notifs.all.length > 0
            spacing: 12

            Item {
                width: parent.width
                height: 18

                Label {
                    text: Notifs.all.length === 1 ? "1 notification" : `${Notifs.all.length} notifications`
                    color: Theme.subtle
                    font.weight: Font.Medium
                }

                Label {
                    anchors.right: parent.right
                    text: "Clear"
                    color: clearArea.containsMouse ? Theme.text : Theme.iris

                    MouseArea {
                        id: clearArea
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifs.clear()
                    }
                }
            }

            ListView {
                width: parent.width
                height: Math.min(contentHeight, 220)
                clip: true
                spacing: 12
                boundsBehavior: Flickable.StopAtBounds
                model: [...Notifs.all].reverse()

                delegate: NotificationText {
                    required property var modelData
                    width: ListView.view.width
                    notification: modelData
                }
            }

            Rule {}
        }

        Column {
            width: parent.width
            visible: root.player !== null
            spacing: 16

            Item {
                width: parent.width
                height: 40

                Column {
                    anchors { left: parent.left; right: controls.left; rightMargin: 8; verticalCenter: parent.verticalCenter }

                    Label {
                        width: parent.width
                        text: root.player?.trackTitle || root.player?.identity || ""
                        font.weight: Font.Medium
                    }

                    Label {
                        width: parent.width
                        text: root.player?.trackArtist ?? ""
                        visible: text !== ""
                        color: Theme.subtle
                        font.pixelSize: 12
                    }
                }

                Row {
                    id: controls
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }

                    IconButton {
                        icon: "prev"
                        enabled: root.player?.canGoPrevious ?? false
                        onClicked: root.player.previous()
                    }

                    IconButton {
                        icon: root.player?.isPlaying ? "pause" : "play"
                        color: Theme.iris
                        enabled: root.player?.canTogglePlaying ?? false
                        onClicked: root.player.togglePlaying()
                    }

                    IconButton {
                        icon: "next"
                        enabled: root.player?.canGoNext ?? false
                        onClicked: root.player.next()
                    }
                }
            }

            Rule {}
        }

        Slider {
            icon: Audio.muted ? "mute" : "volume"
            value: Audio.volume
            color: Audio.muted ? Theme.dim : Theme.iris
            onMoved: v => Audio.setVolume(v)
            onIconClicked: Audio.toggleMute()
        }

        Slider {
            visible: Backlight.available
            icon: "sun"
            value: Backlight.value
            color: Theme.sky
            onMoved: v => Backlight.set(v)
        }

        Rule {}

        Calendar {
            id: calendar
            width: parent.width
            today: clock.date
        }
    }
}
