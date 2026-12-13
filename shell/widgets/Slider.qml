import QtQuick
import qs.common

// Picks a value between 0 and 1. With "steps" it stops at that many places
// only, and shows them.
Item {
    id: root

    property real value: 0
    property int steps: 0

    signal moved(value: real)
    signal released()

    width: parent.width
    implicitHeight: Style.px(20)
    opacity: enabled ? 1 : Theme.disabledOpacity

    Rectangle {
        id: track

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: Style.px(4)
        radius: height / 2
        color: Theme.normal

        Rectangle {
            width: parent.width * root.value
            height: parent.height
            radius: parent.radius
            color: Theme.knob
        }

        Repeater {
            model: root.steps

            Rectangle {
                required property int index

                x: (track.width - width) * index / (root.steps - 1)
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: track.height * 2
                color: Theme.knob
            }
        }
    }

    Rectangle {
        x: Math.max(0, Math.min(root.width - width, root.width * root.value - width / 2))
        anchors.verticalCenter: parent.verticalCenter
        width: Style.px(14)
        height: width
        radius: width / 2
        color: Theme.knob
    }

    MouseArea {
        anchors.fill: parent
        // A panel that scrolls must not take the drag for itself.
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => move(mouse.x)
        onPositionChanged: mouse => move(mouse.x)
        onReleased: root.released()

        function move(x: real): void {
            const value = Math.max(0, Math.min(1, x / width))
            root.moved(root.steps > 1
                ? Math.round(value * (root.steps - 1)) / (root.steps - 1) : value)
        }
    }
}
