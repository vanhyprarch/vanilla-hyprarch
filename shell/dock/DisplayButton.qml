import qs.services
import qs.widgets

DockButton {
    id: root

    icon: "monitor-cog"
    onClicked: panel.toggle()

    ScreenBrightness {
        id: screenBrightness

        output: root.dock.screen.name
    }

    DisplayPanel {
        id: panel

        dock: root.dock
        anchorItem: root
        brightness: screenBrightness
        onOpenChanged: if (open) screenBrightness.refresh()
    }
}
