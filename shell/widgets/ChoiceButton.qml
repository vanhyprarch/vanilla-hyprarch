import QtQuick
import qs.common

// One of a few alternatives shown side by side.
Rectangle {
    id: root

    property alias text: label.text
    property bool selected: false

    signal chosen()

    implicitWidth: Math.max(Style.px(48), label.implicitWidth + Style.rowPadding * 2)
    implicitHeight: Style.controlHeight
    opacity: enabled || selected ? 1 : Theme.disabledOpacity
    color: selected ? Theme.active : mouse.pressed ? Theme.pressed
        : mouse.containsMouse ? Theme.hover : Theme.normal

    Text {
        id: label

        anchors.centerIn: parent
        color: Theme.text
        font.pixelSize: Style.bodySize
        font.weight: root.selected ? Font.Medium : Font.Normal
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: !root.selected
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.chosen()
    }
}
