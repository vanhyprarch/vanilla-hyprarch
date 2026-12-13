pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.common
import qs.services
import qs.widgets

// Pinned applications, the button that adds more, and the running applications
// that are not pinned.
Flickable {
    id: root

    required property var dock
    readonly property int step: dock.px(40) + dock.px(4)

    // While a launcher is dragged: its id and the gap it would drop into.
    property string moving: ""
    property int gap: -1

    contentHeight: Math.max(height, column.height)
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    function drag(id: string, position: point): void {
        moving = id
        const inside = position.x >= 0 && position.x <= width
        // A gap is chosen when the pointer passes the middle of a launcher.
        gap = !inside ? -1 : Math.max(0, Math.min(Apps.pinned.length,
            Math.ceil((position.y - dock.px(40) / 2) / step)))
    }

    function drop(canceled: bool): void {
        if (!canceled && gap >= 0)
            Apps.moveBefore(moving, Apps.pinned[gap]?.id ?? "")
        moving = ""
        gap = -1
    }

    function openMenu(entry: DesktopEntry, button: Item): void {
        menu.entry = entry
        menu.anchorItem = button
        // Asking for another launcher's menu moves the open one there.
        if (menu.open)
            Popups.close()
        menu.toggle()
    }

    MouseArea {
        width: parent.width
        height: parent.height
        onPressed: Popups.close()
    }

    Column {
        id: column

        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: root.dock.px(4)

        Repeater {
            model: Apps.pinned

            LauncherButton {
                id: pinnedButton

                required property DesktopEntry modelData

                dock: root.dock
                entry: modelData
                movable: true
                onMenuRequested: root.openMenu(entry, pinnedButton)
                onDragged: position => root.drag(entry.id, mapToItem(column, position))
                onDropped: canceled => root.drop(canceled)
            }
        }

        Item {
            id: add

            width: root.dock.px(40)
            height: root.dock.px(40)

            Text {
                anchors.centerIn: parent
                text: "+"
                color: Theme.text
                font.pixelSize: root.dock.px(24)
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: picker.toggle()
            }
        }

        Repeater {
            model: Apps.running

            LauncherButton {
                id: runningButton

                required property DesktopEntry modelData

                dock: root.dock
                entry: modelData
                onMenuRequested: root.openMenu(entry, runningButton)
            }
        }
    }

    // Where the dragged launcher would land.
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: column.y + (root.gap === 0 ? 0
            : root.gap * root.step - root.dock.px(4) / 2 - height / 2)
        width: root.dock.px(24)
        height: root.dock.px(2)
        radius: height / 2
        color: Theme.text
        visible: root.gap >= 0
    }

    ScrollMarker {
        view: root
    }

    AppPicker {
        id: picker

        dock: root.dock
        anchorItem: add
    }

    LauncherMenu {
        id: menu

        dock: root.dock
        anchorItem: add
    }
}
