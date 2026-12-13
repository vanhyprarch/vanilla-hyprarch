import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common

// A window in the middle of the monitor in use. Like the panels of the dock,
// its content exists only while it is open.
PanelWindow {
    id: root

    default property Component content
    readonly property bool open: Popups.current === root
    // Room left around it, without the dock.
    readonly property real availableWidth: screen.width - Style.px(48) - dockWidth
    readonly property real availableHeight: screen.height - Style.px(64)
    readonly property int dockWidth:
        Popups.docks.find(dock => dock.screen === screen)?.width ?? 0

    function toggle(): void {
        if (!open)
            screen = Quickshell.screens.find(screen =>
                screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        Popups.toggle(root)
    }

    // Without anchors the compositor centres it in the space beside the dock.
    visible: open
    color: "transparent"
    exclusiveZone: 0
    focusable: true
    WlrLayershell.namespace: "vanhyprarch-overlay"

    Loader {
        anchors.fill: parent
        active: root.open
        focus: true
        sourceComponent: root.content
    }
}
