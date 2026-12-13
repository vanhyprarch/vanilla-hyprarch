import QtQuick
import Quickshell
import qs.common
import qs.services
import qs.widgets

Item {
    id: root

    required property var dock
    required property DesktopEntry entry
    property bool movable: false
    readonly property bool dragging: drag.active

    signal menuRequested()
    // Position of the pointer in this button's coordinates.
    signal dragged(point position)
    signal dropped(bool canceled)

    implicitWidth: dock.px(40)
    implicitHeight: dock.px(40)
    opacity: dragging ? 0.65 : 1

    // The workspaces where the application has windows.
    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: -root.dock.px(1)

        Repeater {
            model: Apps.workspacesOf(root.entry)

            Text {
                required property int modelData

                width: root.dock.px(6)
                height: root.dock.px(8)
                text: modelData
                color: Theme.text
                font.pixelSize: root.dock.px(8)
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    AppIcon {
        anchors.centerIn: parent
        icon: root.entry.icon
        size: root.dock.px(28)
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        gesturePolicy: TapHandler.DragThreshold
        onTapped: {
            Popups.close()
            Apps.activate(root.entry)
        }
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        gesturePolicy: TapHandler.DragThreshold
        onTapped: root.menuRequested()
    }

    DragHandler {
        id: drag

        property bool wasCanceled: false

        enabled: root.movable
        target: null
        onCentroidChanged: if (active) root.dragged(centroid.position)
        onCanceled: wasCanceled = true
        onActiveChanged: {
            if (active)
                wasCanceled = false
            else
                Qt.callLater(() => root.dropped(wasCanceled))
        }
    }
}
