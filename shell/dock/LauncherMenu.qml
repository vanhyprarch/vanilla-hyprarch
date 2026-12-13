import QtQuick
import Quickshell
import qs.common
import qs.services
import qs.widgets

DockPopup {
    id: root

    property DesktopEntry entry: null
    readonly property bool running: entry !== null && Apps.windowsOf(entry).length > 0
    readonly property bool pinned: entry !== null && Settings.launchers.includes(entry.id)

    hanging: true
    panelWidth: Style.menuWidth
    padding: Style.menuPadding

    Column {
        width: parent.width
        spacing: Style.rowGap

        MenuRow {
            visible: root.running
            text: "Open new window"
            onActivated: {
                Popups.close()
                Apps.openNewWindow(root.entry)
            }
        }

        MenuRow {
            text: root.pinned ? "Remove from dock" : "Pin to dock"
            onActivated: {
                Popups.close()
                if (root.pinned)
                    Apps.unpin(root.entry)
                else
                    Apps.pin(root.entry)
            }
        }

        MenuRow {
            visible: root.running
            text: "Close all windows"
            danger: true
            onActivated: {
                Popups.close()
                Apps.closeAll(root.entry)
            }
        }
    }
}
