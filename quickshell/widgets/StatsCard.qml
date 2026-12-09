import QtQuick
import qs.services

Column {
    id: root

    // set while this is on screen, so the polling stops when it isn't
    property bool live: true
    property bool counted: false

    function sync(): void {
        if (live === counted)
            return;
        SysStats.users += live ? 1 : -1;
        counted = live;
    }

    width: parent?.width ?? 344
    spacing: 12

    onLiveChanged: sync()
    Component.onCompleted: sync()
    Component.onDestruction: if (counted)
        SysStats.users--

    component Stat: Item {
        id: stat

        property string icon
        property string label
        property real value
        property string reading
        property color color: Theme.iris

        width: root.width
        height: 20

        Icon {
            id: glyph
            anchors.verticalCenter: parent.verticalCenter
            name: stat.icon
            size: 18
            color: Theme.subtle
            accent: Theme.sky
        }

        Label {
            id: name
            anchors { left: glyph.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
            width: 52
            text: stat.label
            color: Theme.subtle
            font.pixelSize: 13
        }

        Meter {
            anchors { left: name.right; right: number.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
            height: 8
            interactive: false
            value: stat.value
            color: stat.color
        }

        Label {
            id: number
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: 62
            horizontalAlignment: Text.AlignRight
            text: stat.reading
            font { pixelSize: 13; features: ({ tnum: 1 }) }
        }
    }

    Stat {
        icon: "cpu"
        label: "cpu"
        value: SysStats.cpu
        reading: `${Math.round(SysStats.cpu * 100)}%`
        color: SysStats.cpu > 0.85 ? Theme.love : Theme.iris
    }

    Stat {
        icon: "memory"
        label: "memory"
        value: SysStats.mem
        reading: `${SysStats.gib(SysStats.memUsed)} G`
        color: SysStats.mem > 0.85 ? Theme.love : Theme.sky
    }

    Stat {
        visible: SysStats.temp >= 0
        icon: "temp"
        label: "temp"
        value: SysStats.temp / 100
        reading: `${Math.round(SysStats.temp)}°`
        color: SysStats.temp > 80 ? Theme.love : Theme.pink
    }

    Stat {
        icon: "disk"
        label: "disk"
        value: SysStats.disk
        reading: `${Math.round(SysStats.diskUsed / 1048576)} G`
        color: SysStats.disk > 0.9 ? Theme.love : Theme.iris
    }
}
