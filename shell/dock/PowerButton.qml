import qs.services
import qs.widgets

DockButton {
    id: root

    icon: Idle.caffeine ? "coffee" : "zap"
    onClicked: panel.toggle()

    PowerPanel {
        id: panel

        dock: root.dock
        anchorItem: root
    }
}
