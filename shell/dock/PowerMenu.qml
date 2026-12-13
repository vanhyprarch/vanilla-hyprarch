pragma ComponentBehavior: Bound

import QtQuick
import qs.common
import qs.services
import qs.widgets

Item {
    id: root

    required property var dock

    implicitWidth: dock.px(40)
    implicitHeight: dock.px(40)

    Text {
        anchors.centerIn: parent
        // The glyph is not centred in its own box.
        anchors.horizontalCenterOffset: root.dock.px(1)
        anchors.verticalCenterOffset: root.dock.px(4)
        text: "⏻"
        color: Theme.text
        font.pixelSize: root.dock.px(24)
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: popup.toggle()
    }

    DockPopup {
        id: popup

        dock: root.dock
        anchorItem: root
        panelWidth: Style.menuWidth
        padding: Style.menuPadding

        Column {
            id: menu

            property var pending: null

            spacing: pending ? Style.px(10) : Style.rowGap

            Repeater {
                model: menu.pending ? [] : Power.actions

                MenuRow {
                    required property var modelData

                    text: modelData.label
                    onActivated: {
                        if (modelData.confirm)
                            menu.pending = modelData
                        else
                            Power.run(modelData)
                    }
                }
            }

            Text {
                visible: menu.pending !== null
                width: parent.width
                height: Style.menuRowHeight
                text: menu.pending ? menu.pending.label + "?" : ""
                color: Theme.text
                font.pixelSize: Style.bodySize
                font.weight: Font.Medium
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            Row {
                visible: menu.pending !== null
                spacing: Style.px(10)

                TextButton {
                    width: (menu.width - parent.spacing) / 2
                    text: "Cancel"
                    onClicked: menu.pending = null
                }

                TextButton {
                    width: (menu.width - parent.spacing) / 2
                    text: "Confirm"
                    danger: true
                    onClicked: Power.run(menu.pending)
                }
            }
        }
    }
}
