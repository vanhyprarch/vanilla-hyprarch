pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.common
import qs.services
import qs.widgets

// Every installed application, to pin one to the dock.
DockPopup {
    hanging: true
    panelWidth: Style.pickerWidth

    ListView {
        id: list

        implicitHeight: Math.min(contentHeight, Style.px(360) - Style.padding * 2)
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        model: [...DesktopEntries.applications.values]
            .sort((a, b) => a.name.localeCompare(b.name))

        ScrollMarker {
            view: list
        }

        delegate: ActionRow {
            id: row

            required property DesktopEntry modelData
            readonly property bool pinned: Settings.launchers.includes(modelData.id)

            width: list.width - Style.px(11)
            text: modelData.name
            textSize: Style.bodySize
            enabled: !pinned
            onActivated: {
                Popups.close()
                Apps.pin(modelData)
            }

            leading: AppIcon {
                icon: row.modelData.icon
                size: Style.iconSize
            }
            trailing: Text {
                visible: row.pinned
                text: "Added"
                color: Theme.muted
                font.pixelSize: Style.detailSize
            }
        }
    }
}
