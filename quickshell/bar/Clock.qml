import QtQuick
import Quickshell
import qs.services
import qs.widgets

// laid out like the login screen's clock, stacked
MouseArea {
    implicitWidth: Theme.barWidth
    implicitHeight: digits.implicitHeight
    cursorShape: Qt.PointingHandCursor
    onClicked: Ui.toggle("panel")

    component Digits: Row {
        id: pair

        property string text
        property color color

        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Repeater {
            model: 2

            Digit {
                required property int index
                value: parseInt(pair.text[index])
                color: pair.color
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        id: digits
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        Digits {
            text: Qt.formatTime(clock.date, "HH")
            color: Theme.text
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 24
            height: 2
            color: Theme.sky
        }

        Digits {
            text: Qt.formatTime(clock.date, "mm")
            color: Theme.iris
        }
    }
}
