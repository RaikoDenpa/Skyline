import QtQuick
import Quickshell.Services.Mpris
import qs.services

Column {
    id: root

    readonly property MprisPlayer player: Media.player

    width: parent?.width ?? 344
    spacing: 14

    Item {
        width: parent.width
        height: 96

        Rectangle {
            id: art
            width: 96
            height: 96
            color: Theme.overlay

            Icon {
                anchors.centerIn: parent
                name: "music"
                size: 34
                color: Theme.muted
                accent: Theme.dim
                visible: cover.status !== Image.Ready
            }

            Image {
                id: cover
                anchors.fill: parent
                source: Media.art ? `file://${Media.art}` : ""
                sourceSize: Qt.size(192, 192)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            anchors { left: art.right; leftMargin: 16; right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 3

            Label {
                width: parent.width
                text: (root.player?.identity ?? "").toUpperCase()
                color: Media.accent
                font { pixelSize: 11; letterSpacing: 2; weight: Font.Medium }
                bottomPadding: 4
            }

            Label {
                width: parent.width
                text: root.player?.trackTitle || "Nothing playing"
                font { pixelSize: 16; weight: Font.Medium }
            }

            Label {
                width: parent.width
                text: root.player?.trackArtist ?? ""
                visible: text !== ""
                color: Theme.subtle
                font.pixelSize: 13
            }

            Label {
                width: parent.width
                text: root.player?.trackAlbum ?? ""
                visible: text !== ""
                color: Theme.muted
                font.pixelSize: 12
            }
        }
    }

    Column {
        width: parent.width
        spacing: 6
        visible: Media.length > 0

        Meter {
            width: parent.width
            height: 4
            value: Media.progress
            color: Media.accent
            interactive: root.player?.canSeek ?? false
            onMoved: v => Media.seek(v)
        }

        Item {
            width: parent.width
            height: 14

            Label {
                text: Media.time(root.player?.position ?? 0)
                color: Theme.muted
                font { pixelSize: 11; features: ({ tnum: 1 }) }
            }

            Label {
                anchors.right: parent.right
                text: Media.time(Media.length)
                color: Theme.muted
                font { pixelSize: 11; features: ({ tnum: 1 }) }
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 22

        IconButton {
            icon: "prev"
            enabled: root.player?.canGoPrevious ?? false
            onClicked: root.player.previous()
        }

        IconButton {
            icon: Media.playing ? "pause" : "play"
            color: Media.accent
            enabled: root.player?.canTogglePlaying ?? false
            onClicked: root.player.togglePlaying()
        }

        IconButton {
            icon: "next"
            enabled: root.player?.canGoNext ?? false
            onClicked: root.player.next()
        }
    }

    Visualizer {
        width: parent.width
        visible: Prefs.visualizer
    }
}
