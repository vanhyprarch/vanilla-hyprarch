import QtQuick
import Quickshell
import qs.common
import qs.widgets

Column {
    id: root

    required property var dock

    spacing: dock.px(4)

    component Line: Text {
        property int size: 11
        property int lineHeight: 17

        anchors.horizontalCenter: parent.horizontalCenter
        height: root.dock.px(lineHeight)
        color: Theme.text
        font.pixelSize: root.dock.px(size)
        verticalAlignment: Text.AlignVCenter
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    AppIcon {
        id: icon

        anchors.horizontalCenter: parent.horizontalCenter
        icon: "calendar"
        size: root.dock.px(28)

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: calendar.toggle()
        }
    }

    Line { text: Qt.formatDateTime(clock.date, "ddd"); lineHeight: 15 }
    Line { text: Qt.formatDateTime(clock.date, "d MMM") }
    Line { text: Qt.formatDateTime(clock.date, "HH:mm"); size: 13 }

    Calendar {
        id: calendar

        dock: root.dock
        anchorItem: icon
        today: clock.date
    }
}
