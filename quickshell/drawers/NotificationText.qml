import QtQuick
import Quickshell.Services.Notifications
import qs.services
import qs.widgets

Column {
    id: root

    required property Notification notification

    spacing: 2

    Label {
        width: parent.width
        text: root.notification?.appName ?? ""
        visible: text !== ""
        color: root.notification?.urgency === NotificationUrgency.Critical ? Theme.love : Theme.muted
        font.pixelSize: 12
    }

    Label {
        width: parent.width
        text: root.notification?.summary ?? ""
        font.weight: Font.Medium
    }

    Label {
        width: parent.width
        text: root.notification?.body ?? ""
        visible: text !== ""
        textFormat: Text.StyledText
        wrapMode: Text.Wrap
        maximumLineCount: 4
        color: Theme.subtle
        font.pixelSize: 13
    }
}
