import QtQuick
import qs.common

// A clickable line of a menu or a list: icon, one or two lines of text, and
// something on the right.
Rectangle {
    id: root

    property string text
    property string detail
    property Component leading: null
    property Component trailing: null
    property int textSize: Style.largeSize
    property int weight: Font.Medium
    // Chosen with the keyboard, currently in use, destructive, only informative.
    property bool current: false
    property bool selected: false
    property color selectedColor: Theme.active
    property bool danger: false
    property bool informative: false
    readonly property bool interactive: enabled && !informative

    signal activated()

    implicitHeight: detail === "" ? Style.rowHeight : Style.detailedRowHeight
    opacity: enabled || informative ? 1 : Theme.disabledOpacity
    color: mouse.pressed ? (danger ? Theme.dangerPressed : Theme.pressed)
        : interactive && current ? Theme.active
            : selected ? selectedColor
                : mouse.containsMouse ? Theme.hover : "transparent"

    // Below the rest, so that a button on the right gets its own clicks.
    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.activated()
    }

    Loader {
        id: left

        anchors.left: parent.left
        anchors.leftMargin: Style.rowPadding
        anchors.verticalCenter: parent.verticalCenter
        sourceComponent: root.leading
    }

    Column {
        anchors.left: root.leading ? left.right : parent.left
        anchors.right: root.trailing ? right.left : parent.right
        anchors.margins: Style.rowPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.rowGap

        Text {
            width: parent.width
            text: root.text
            textFormat: Text.PlainText
            color: root.danger ? Theme.danger : Theme.text
            font.pixelSize: root.textSize
            font.weight: root.weight
            elide: Text.ElideRight
        }

        Text {
            visible: root.detail !== ""
            width: parent.width
            text: root.detail
            textFormat: Text.PlainText
            color: Theme.muted
            font.pixelSize: Style.detailSize
            elide: Text.ElideRight
        }
    }

    Loader {
        id: right

        anchors.right: parent.right
        anchors.rightMargin: Style.rowPadding
        anchors.verticalCenter: parent.verticalCenter
        sourceComponent: root.trailing
    }
}
