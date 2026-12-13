pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import qs.common

Column {
    id: root

    required property var dock
    // Looked up by name so that it follows monitors being plugged in and out.
    readonly property HyprlandMonitor monitor: Hyprland.monitors.values
        .find(monitor => monitor.name === dock.screen.name) ?? null

    spacing: dock.px(1)

    Repeater {
        model: 5

        Text {
            id: button

            required property int index
            readonly property int number: index + 1

            width: root.dock.px(40)
            height: root.dock.px(28)
            text: number
            color: Theme.text
            font.pixelSize: root.dock.px(13)
            font.weight: root.monitor?.activeWorkspace?.id === number
                ? Font.Bold : Font.Normal
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Popups.close()
                    Hyprland.dispatch(`hl.dsp.focus({ workspace = "${button.number}" })`)
                }
            }
        }
    }
}
