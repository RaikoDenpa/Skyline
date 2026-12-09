import QtQuick
import qs.services

// same gradient as the cava config: blue, purple, pink
Item {
    id: root

    property int count: 24
    readonly property int spacing: 3
    readonly property real bar: (width - (count - 1) * spacing) / count

    implicitHeight: 36

    Repeater {
        model: root.count

        Rectangle {
            required property int index
            readonly property real level: Cava.bars[index] ?? 0

            x: index * (root.bar + root.spacing)
            anchors.bottom: parent.bottom
            width: root.bar
            height: Math.max(2, level * root.height)
            color: {
                const t = index / (root.count - 1);
                return t < 0.5 ? Qt.tint(Theme.sky, Qt.alpha(Theme.iris, t * 2)) : Qt.tint(Theme.iris, Qt.alpha(Theme.pink, (t - 0.5) * 2));
            }
            opacity: Media.playing ? 1 : 0.35

            Behavior on height {
                NumberAnimation { duration: 80 }
            }
        }
    }
}
