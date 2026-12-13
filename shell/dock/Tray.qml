pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.impl
import Quickshell
import Quickshell.Services.SystemTray
import qs.common

Column {
    id: root

    required property var dock

    visible: SystemTray.items.values.length > 0
    spacing: dock.px(2)

    Repeater {
        model: SystemTray.items

        Item {
            id: button

            required property SystemTrayItem modelData
            // Only these are meant to be tinted: doing it to every icon ruined
            // the coloured ones.
            readonly property bool symbolic:
                /^image:\/\/icon\/[^?]*-symbolic(\.\w+)?(\?|$)/.test(modelData.icon)

            width: root.dock.px(32)
            height: root.dock.px(32)

            // A plain Image: IconImage crops the edge of application icons at
            // fractional scales.
            Image {
                id: icon

                anchors.centerIn: parent
                width: root.dock.px(22)
                height: width
                source: button.symbolic ? "" : button.modelData.icon
                sourceSize: Qt.size(width, height)
                fillMode: Image.PreserveAspectFit
                mipmap: true
            }

            IconImage {
                anchors.fill: icon
                source: button.symbolic ? button.modelData.icon : ""
                sourceSize: icon.sourceSize
                color: Theme.text
                fillMode: Image.PreserveAspectFit
                mipmap: true
            }

            QsMenuAnchor {
                id: menu

                menu: button.modelData.menu
                anchor.item: button
                anchor.edges: Edges.Right | Edges.Top
                anchor.gravity: Edges.Right | Edges.Bottom
                // Open at the edge of the dock, not of the icon.
                anchor.margins.right: -(root.dock.width - button.width) / 2
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    const item = button.modelData
                    Popups.close()
                    if (mouse.button === Qt.MiddleButton)
                        item.secondaryActivate()
                    else if (mouse.button === Qt.LeftButton && !item.onlyMenu)
                        item.activate()
                    else if (item.hasMenu)
                        menu.open()
                }
            }
        }
    }
}
