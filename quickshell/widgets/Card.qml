import QtQuick
import qs.services

// a box on the desktop, drawn like an unfocused window
Rectangle {
    property int padding: 18
    default property alias content: box.data

    width: parent?.width ?? 360
    implicitHeight: box.childrenRect.height + 2 * padding
    color: Theme.base
    border { width: Theme.border; color: Theme.overlay }

    Item {
        id: box
        x: parent.padding
        y: parent.padding
        width: parent.width - 2 * parent.padding
        height: childrenRect.height
    }
}
