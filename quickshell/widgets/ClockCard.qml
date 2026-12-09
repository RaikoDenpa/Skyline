import QtQuick
import Quickshell
import qs.services

Column {
    id: root

    readonly property int hour: clock.date.getHours()
    readonly property string greeting: hour < 5 ? "Up late" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening"

    width: parent?.width ?? 344
    spacing: 12

    component Big: Item {
        id: big

        property int value
        property color color
        readonly property real k: 3.2

        width: 10 * k
        height: 18 * k

        Digit {
            scale: big.k
            transformOrigin: Item.TopLeft
            value: big.value
            color: big.color
            stroke: 1.15
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Label {
        text: `${root.greeting}, ${Quickshell.env("USER")}`
        color: Theme.muted
        font.pixelSize: 13
    }

    Row {
        spacing: 8

        Big { value: Math.floor(root.hour / 10); color: Theme.text }
        Big { value: root.hour % 10; color: Theme.text }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14
            leftPadding: 4
            rightPadding: 4

            Repeater {
                model: 2
                Rectangle { width: 5; height: 5; color: Theme.sky }
            }
        }

        Big { value: Math.floor(clock.date.getMinutes() / 10); color: Theme.iris }
        Big { value: clock.date.getMinutes() % 10; color: Theme.iris }
    }

    Label {
        text: Qt.formatDate(clock.date, "dddd, d MMMM")
        color: Theme.subtle
        font.pixelSize: 14
    }

    Row {
        visible: Weather.ready
        spacing: 12
        topPadding: 4

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Weather.icon
            size: 30
            color: Theme.text
            accent: Theme.sky
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: `${Weather.temp}°`
            font { pixelSize: 26; weight: Font.Medium; features: ({ tnum: 1 }) }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            Label {
                text: Weather.description
                font.pixelSize: 13
            }

            Label {
                text: `${Weather.high}° / ${Weather.low}°${Weather.place ? "  ·  " + Weather.place : ""}`
                color: Theme.muted
                font { pixelSize: 12; features: ({ tnum: 1 }) }
            }
        }
    }
}
