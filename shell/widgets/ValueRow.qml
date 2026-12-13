import QtQuick
import qs.common

// The name of something on the left and its value on the right.
Item {
    property alias text: label.text
    property alias value: value.text

    width: parent.width
    height: Style.compactRowHeight

    Label {
        id: label

        anchors.left: parent.left
        anchors.right: value.left
        anchors.rightMargin: Style.contentGap
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
    }

    Text {
        id: value

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.muted
        font.pixelSize: Style.bodySize
    }
}
