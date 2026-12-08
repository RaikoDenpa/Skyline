import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.widgets

Drawer {
    id: root

    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay).sort((a, b) => a.name.localeCompare(b.name))
    readonly property var results: {
        const q = field.text.trim().toLowerCase();
        if (!q)
            return apps;
        return apps.map(app => ({ app, score: rank(app, q) })).filter(r => r.score > 0).sort((a, b) => b.score - a.score).map(r => r.app);
    }

    function rank(app: DesktopEntry, q: string): int {
        const name = app.name.toLowerCase();
        if (name.startsWith(q))
            return 4;
        if (name.split(/[\s-]+/).some(word => word.startsWith(q)))
            return 3;
        if (name.includes(q))
            return 2;
        return [app.genericName, ...app.keywords].some(k => k.toLowerCase().startsWith(q)) ? 1 : 0;
    }

    // first match wins, so put the specific ones up top
    readonly property var kinds: [
        ["TerminalEmulator", "terminal"],
        ["WebBrowser", "web"],
        ["FileManager", "files"],
        ["InstantMessaging", "chat"],
        ["Chat", "chat"],
        ["Email", "chat"],
        ["Game", "game"],
        ["IDE", "code"],
        ["Development", "code"],
        ["Graphics", "image"],
        ["Music", "music"],
        ["Audio", "music"],
        ["AudioVideo", "video"],
        ["Video", "video"],
        ["TextEditor", "text"],
        ["Office", "text"],
        ["Settings", "settings"],
        ["System", "settings"],
        ["Network", "web"]
    ]

    function glyph(app: DesktopEntry): string {
        return kinds.find(k => app.categories.includes(k[0]))?.[1] ?? "app";
    }

    function launch(app: DesktopEntry): void {
        if (!app)
            return;
        Ui.close();
        // execute() ignores Terminal=true
        if (app.runInTerminal)
            Quickshell.execDetached({ command: ["kitty", ...app.command], workingDirectory: app.workingDirectory });
        else
            app.execute();
    }

    name: "launcher"
    padding: 0
    anchors { left: true; top: true }
    implicitWidth: 380
    implicitHeight: 56 + 10 * 40 + 10
    frameHeight: 56 + Math.max(1, Math.min(10, results.length)) * 40 + 10

    onOpened: {
        field.clear();
        field.forceActiveFocus();
        list.currentIndex = 0;
    }

    Item {
        id: prompt
        width: parent.width
        height: 56

        Icon {
            id: lens
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            color: Theme.iris
        }

        TextInput {
            id: field
            anchors { left: lens.right; leftMargin: 14; right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
            focus: true
            clip: true
            color: Theme.text
            selectionColor: Theme.dark
            font { family: Theme.sans; pixelSize: 16 }
            onTextChanged: list.currentIndex = 0
            onAccepted: root.launch(root.results[list.currentIndex])

            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onBacktabPressed: list.decrementCurrentIndex()
        }
    }

    Label {
        anchors { top: prompt.bottom; left: parent.left; margins: 18; topMargin: 10 }
        visible: root.results.length === 0
        text: "Nothing called that"
        color: Theme.muted
    }

    ListView {
        id: list
        anchors { top: prompt.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; margins: Theme.border; bottomMargin: 10 }
        clip: true
        model: root.results
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds

        delegate: MouseArea {
            id: row

            required property int index
            required property DesktopEntry modelData
            readonly property bool current: ListView.isCurrentItem

            width: list.width
            height: 40
            hoverEnabled: true
            onPositionChanged: list.currentIndex = index
            onClicked: root.launch(modelData)

            Rectangle {
                anchors.fill: parent
                color: Theme.overlay
                visible: row.current
            }

            Item {
                id: icon
                x: 16
                width: 22
                height: 22
                anchors.verticalCenter: parent.verticalCenter

                Icon {
                    size: 22
                    visible: Theme.appGlyphs
                    name: root.glyph(row.modelData)
                    color: row.current ? Theme.iris : Theme.muted
                    accent: row.current ? Theme.sky : Theme.muted
                }

                IconImage {
                    anchors.fill: parent
                    visible: !Theme.appGlyphs
                    source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
                }
            }

            Label {
                id: title
                anchors { left: icon.right; leftMargin: 12; verticalCenter: parent.verticalCenter }
                width: Math.min(implicitWidth, row.width - x - 16)
                text: row.modelData.name
                color: row.current ? Theme.text : Theme.subtle
            }

            Label {
                anchors { left: title.right; leftMargin: 10; right: parent.right; rightMargin: 16; baseline: title.baseline }
                horizontalAlignment: Text.AlignRight
                visible: row.current
                text: row.modelData.genericName
                color: Theme.muted
                font.pixelSize: 12
            }
        }
    }
}
