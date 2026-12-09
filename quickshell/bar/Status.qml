import QtQuick
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.services
import qs.widgets

MouseArea {
    id: root

    readonly property var link: Networking.devices.values.find(d => d.connected) ?? null
    readonly property bool wifi: link?.type === DeviceType.Wifi
    readonly property real signal: wifi ? link.networks.values.find(n => n.connected)?.signalStrength ?? 0 : 0
    readonly property UPowerDevice battery: UPower.displayDevice

    implicitWidth: 20
    implicitHeight: icons.implicitHeight
    cursorShape: Qt.PointingHandCursor
    onClicked: Ui.toggle("panel")
    onWheel: e => Audio.setVolume(Audio.volume + Math.sign(e.angleDelta.y) * 0.05)

    Column {
        id: icons
        spacing: 12

        Icon {
            name: "coffee"
            color: Theme.iris
            visible: Ui.caffeine
        }

        Icon {
            name: Ui.dnd ? "dnd" : "bell"
            color: Ui.dnd ? Theme.muted : Theme.pink
            visible: Ui.dnd || Notifs.all.length > 0
        }

        Icon {
            name: Audio.muted ? "mute" : "volume"
            color: Audio.muted ? Theme.muted : Theme.subtle
        }

        Icon {
            name: root.link ? "wired" : "offline"
            color: root.link ? Theme.subtle : Theme.muted
            visible: !root.wifi
        }

        // unlit tubes behind, signal in front
        Icon {
            name: "wifi3"
            color: Theme.dark
            visible: root.wifi

            Icon {
                name: root.signal > 0.66 ? "wifi3" : root.signal > 0.33 ? "wifi2" : "wifi1"
            }
        }

        Icon {
            id: cell

            readonly property real level: root.battery?.percentage ?? 0
            readonly property bool low: UPower.onBattery && level <= 0.15

            name: UPower.onBattery ? "battery" : "charging"
            color: low ? Theme.love : Theme.subtle
            size: 22
            visible: root.battery?.isLaptopBattery ?? false

            Rectangle {
                x: 9
                y: 17 - height
                width: 4
                height: Math.max(1, Math.round(cell.level * 10))
                color: cell.low ? Theme.love : Theme.sky
                visible: UPower.onBattery
            }
        }
    }
}
