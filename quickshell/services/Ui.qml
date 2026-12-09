pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    property string open: ""
    property bool dnd: false
    property bool caffeine: false
    property var trayItem: null
    property list<QtObject> bars

    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null
    // pinned when a drawer opens so it doesn't hop outputs under the cursor
    property ShellScreen screen: null

    function toggle(name: string): void {
        if (open === name) {
            close();
            return;
        }
        screen = focusedScreen;
        open = name;
    }

    function showTray(item: var): void {
        const same = open === "tray" && trayItem === item;
        close();
        if (same)
            return;
        trayItem = item;
        toggle("tray");
    }

    function close(): void {
        open = "";
    }
}
