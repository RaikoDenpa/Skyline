import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.bar
import qs.desktop
import qs.drawers
import qs.services

ShellRoot {
    component Shortcut: GlobalShortcut {
        appid: "skyline"
        onPressed: Ui.toggle(name)
    }

    Shortcut { name: "launcher"; description: "Launcher" }
    Shortcut { name: "panel"; description: "Calendar, sound, notifications" }
    Shortcut { name: "session"; description: "Lock, log out, power" }
    Shortcut { name: "dashboard"; description: "Clock, music, system" }

    // qs -p ~/.config/quickshell/skyline ipc call ui toggle launcher
    IpcHandler {
        target: "ui"
        function toggle(name: string): void { Ui.toggle(name); }
    }

    Variants {
        model: Quickshell.screens
        Wallpaper {}
    }

    Variants {
        model: Quickshell.screens
        DesktopWidgets {}
    }

    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Launcher {}
    Panel {}
    Dashboard {}
    Session {}
    TrayMenu {}
    Toasts {}
    Osd {}
}
