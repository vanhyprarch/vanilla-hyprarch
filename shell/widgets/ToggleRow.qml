import QtQuick
import qs.common

// A setting that is either on or off.
Item {
    id: root

    property alias text: label.text
    property alias detail: note.text
    // The current state in words, next to the switch.
    property alias status: state.text
    property bool checked: false

    signal toggled()

    width: parent.width
    height: Style.px(42)

    Column {
        anchors.left: parent.left
        anchors.right: state.left
        anchors.rightMargin: Style.contentGap
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.rowGap

        Label {
            id: label

            width: parent.width
            elide: Text.ElideRight
        }

        Note {
            id: note

            width: parent.width
            visible: text !== ""
            elide: Text.ElideRight
        }
    }

    Note {
        id: state

        anchors.right: track.left
        anchors.rightMargin: text ? Style.contentGap : 0
        anchors.verticalCenter: parent.verticalCenter
    }

    Rectangle {
        id: track

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Style.px(42)
        height: knob.height + Style.px(3) * 2
        opacity: root.enabled ? 1 : Theme.disabledOpacity
        color: root.checked ? Theme.active : Theme.normal

        Rectangle {
            id: knob

            x: root.checked ? parent.width - width - y : y
            y: Style.px(3)
            width: Style.px(16)
            height: width
            color: Theme.knob

            Behavior on x {
                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
            }
        }
    }

    MouseArea {
        anchors.fill: track
        anchors.topMargin: -(root.height - track.height) / 2
        anchors.bottomMargin: anchors.topMargin
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
