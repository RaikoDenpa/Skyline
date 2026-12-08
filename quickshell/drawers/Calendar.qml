import QtQuick
import qs.services
import qs.widgets

Column {
    id: root

    required property date today
    property int offset: 0

    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int weekStart: Qt.locale().firstDayOfWeek % 7
    readonly property int lead: (month.getDay() - weekStart + 7) % 7
    readonly property real cell: Math.floor(width / 7)

    spacing: 6

    Label {
        text: Qt.formatDate(root.month, root.month.getFullYear() === root.today.getFullYear() ? "MMMM" : "MMMM yyyy")
        color: Theme.subtle
        font.weight: Font.Medium
        leftPadding: 8
    }

    Grid {
        columns: 7

        Repeater {
            model: 7

            Label {
                required property int index
                width: root.cell
                height: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: Qt.locale().dayName((root.weekStart + index) % 7, Locale.ShortFormat).slice(0, 2)
                color: Theme.muted
                font.pixelSize: 12
            }
        }

        Repeater {
            model: 42

            Rectangle {
                id: day

                required property int index
                readonly property date date: new Date(root.month.getFullYear(), root.month.getMonth(), 1 + index - root.lead)
                readonly property bool isToday: date.toDateString() === root.today.toDateString()

                width: root.cell
                height: 28
                color: isToday ? Theme.iris : "transparent"

                Label {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    font.pixelSize: 13
                    color: day.isToday ? Theme.base : day.date.getMonth() === root.month.getMonth() ? Theme.text : Theme.dim
                }
            }
        }
    }

    WheelHandler {
        onWheel: e => root.offset -= Math.sign(e.angleDelta.y)
    }
}
