import QtQuick
import qs.common
import qs.services
import qs.widgets

// The battery, on laptops, and the Power & Idle panel, which both open.
Column {
    id: root

    required property var dock

    DockButton {
        dock: root.dock
        visible: Battery.present
        icon: Battery.icon
        color: Battery.low ? Theme.danger : Theme.text
        onClicked: panel.toggle()
    }

    DockButton {
        id: button

        dock: root.dock
        icon: Idle.caffeine ? "coffee" : "zap"
        onClicked: panel.toggle()
    }

    PowerPanel {
        id: panel

        dock: root.dock
        anchorItem: button
    }
}
