pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// One popup or overlay at a time. Opening another one, or clicking anywhere
// else, closes it.
Singleton {
    id: root

    property var current: null
    // Clicks on a dock must reach it even while a popup holds the focus.
    property var docks: []

    function toggle(window): void {
        current = current === window ? null : window
    }

    function close(): void {
        current = null
    }

    HyprlandFocusGrab {
        active: root.current !== null
        windows: root.current ? [root.current].concat(root.docks) : []
        onCleared: root.close()
    }
}
