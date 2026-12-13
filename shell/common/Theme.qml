pragma Singleton

import QtQuick
import Quickshell

// The palette. Everything except the first group is derived from it.
Singleton {
    readonly property bool dark: Settings.darkMode

    readonly property color background: dark ? "#1C1714" : "#FFF8F5"
    readonly property color surface: dark ? "#302E2D" : "#ECEAE9"
    readonly property color text: dark ? "#F4F4F3" : "#3A3A3A"
    readonly property color brand: dark ? "#C07A52" : "#8D4C2B"
    readonly property color danger: dark ? "#E06C5F" : "#A33A32"

    readonly property color muted: tint(text, 0.60)
    readonly property color knob: tint(text, dark ? 0.80 : 0.90)
    readonly property color separator: tint(text, 0.12)
    readonly property color focus: tint(text, 0.25)
    // Opaque, because the panel edge is drawn over whatever is below it.
    readonly property color outline: mix(surface, text, dark ? 0.18 : 0.50)

    // Fills of controls, from idle to pressed.
    readonly property color normal: tint(text, 0.04)
    readonly property color hover: tint(text, 0.08)
    readonly property color active: tint(text, 0.18)
    readonly property color pressed: tint(text, 0.22)
    readonly property color dangerPressed: tint(danger, 0.22)

    readonly property real disabledOpacity: 0.40

    function tint(color: color, strength: real): color {
        return Qt.rgba(color.r, color.g, color.b, strength)
    }

    function mix(base: color, over: color, strength: real): color {
        return Qt.rgba(base.r + (over.r - base.r) * strength,
            base.g + (over.g - base.g) * strength,
            base.b + (over.b - base.b) * strength, 1)
    }
}
