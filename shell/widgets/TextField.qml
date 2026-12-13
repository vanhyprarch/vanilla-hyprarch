import QtQuick
import qs.common

// A single line of text to type.
FocusScope {
    id: root

    property alias text: input.text
    property alias echoMode: input.echoMode
    property alias placeholder: hint.text
    property int textSize: Style.bodySize

    signal accepted()
    signal cancelled()

    width: parent.width
    implicitHeight: Style.px(30)

    Rectangle {
        anchors.fill: parent
        color: input.activeFocus ? Theme.hover : Theme.normal
        border.width: 1
        border.color: input.activeFocus ? Theme.focus : Theme.separator
    }

    Text {
        id: hint

        anchors.fill: input
        visible: input.text === ""
        color: Theme.muted
        font.pixelSize: root.textSize
        verticalAlignment: Text.AlignVCenter
    }

    TextInput {
        id: input

        anchors.fill: parent
        anchors.leftMargin: Style.rowPadding
        anchors.rightMargin: Style.rowPadding
        focus: true
        clip: true
        color: Theme.text
        selectionColor: Theme.active
        selectedTextColor: Theme.text
        font.pixelSize: root.textSize
        verticalAlignment: TextInput.AlignVCenter
        onAccepted: root.accepted()
        Keys.onEscapePressed: root.cancelled()
    }
}
