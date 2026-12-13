import QtQuick
import qs.common

// A small action at the end of a row, for what should not happen by accident.
Rectangle {
    id: root

    property alias text: label.text

    signal clicked()

    implicitWidth: label.implicitWidth + Style.px(10)
    implicitHeight: Style.px(22)
    color: mouse.pressed ? Theme.dangerPressed
        : mouse.containsMouse ? Theme.tint(Theme.danger, 0.14) : "transparent"

    Text {
        id: label

        anchors.centerIn: parent
        color: Theme.danger
        font.pixelSize: Style.captionSize
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
