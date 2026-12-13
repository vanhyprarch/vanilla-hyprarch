import QtQuick
import qs.common

Rectangle {
    id: root

    property string text
    property bool danger: false

    signal clicked()

    implicitHeight: Style.px(34)
    opacity: enabled ? 1 : Theme.disabledOpacity
    color: danger ? Theme.danger : mouse.pressed ? Theme.pressed
        : mouse.containsMouse ? Theme.hover : Theme.normal

    // A filled button shows its state on top of the colour.
    Rectangle {
        anchors.fill: parent
        visible: root.danger
        color: mouse.pressed ? Theme.pressed
            : mouse.containsMouse ? Theme.hover : "transparent"
    }

    Text {
        anchors.fill: parent
        anchors.margins: Style.rowPadding
        text: root.text
        color: root.danger ? Theme.background : Theme.text
        font.pixelSize: Style.bodySize
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
