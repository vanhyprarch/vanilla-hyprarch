import QtQuick
import qs.common

// A system icon of the dock.
Item {
    id: root

    required property var dock
    required property string icon
    property color color: Theme.text
    property bool dimmed: false

    signal clicked()

    implicitWidth: dock.px(36)
    implicitHeight: dock.px(36)

    Icon {
        anchors.centerIn: parent
        icon: root.icon
        color: root.color
        size: root.dock.px(20)
        opacity: root.dimmed ? Theme.disabledOpacity : 1
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
