import QtQuick
import qs.common

// The name of a setting, and a value between the buttons that change it.
Item {
    id: root

    property alias text: label.text
    property alias value: value.text
    property bool canDecrease: true
    property bool canIncrease: true

    signal decreased()
    signal increased()

    width: parent.width
    height: Style.px(42)

    Label {
        id: label

        anchors.left: parent.left
        anchors.right: controls.left
        anchors.rightMargin: Style.contentGap
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
    }

    Row {
        id: controls

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.rowGap

        ChoiceButton {
            width: Style.px(32)
            text: "−"
            enabled: root.canDecrease
            onChosen: root.decreased()
        }

        // As wide as it gets, so that the buttons stay below the pointer.
        Text {
            id: value

            width: Style.px(52)
            height: parent.height
            color: Theme.muted
            font.pixelSize: Style.bodySize
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        ChoiceButton {
            width: Style.px(32)
            text: "+"
            enabled: root.canIncrease
            onChosen: root.increased()
        }
    }
}
