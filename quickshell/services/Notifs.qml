pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property var all: server.trackedNotifications.values
    property var toasts: []

    function hide(n: Notification): void {
        toasts = toasts.filter(t => t !== n);
        if (n.transient)
            n.expire();
    }

    function clear(): void {
        for (const n of [...all])
            n.dismiss();
    }

    NotificationServer {
        id: server

        actionsSupported: true
        imageSupported: true
        bodyMarkupSupported: true

        onNotification: n => {
            n.tracked = true;
            if (Ui.dnd && n.urgency !== NotificationUrgency.Critical)
                return;
            n.closed.connect(() => root.toasts = root.toasts.filter(t => t !== n));
            root.toasts = [n, ...root.toasts].slice(0, 4);
        }
    }
}
