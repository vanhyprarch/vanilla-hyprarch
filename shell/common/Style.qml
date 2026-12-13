pragma Singleton

import QtQuick
import Quickshell

// Sizes of panels and text. They follow the Text Size chosen by the user; the
// dock has its own scale, see Dock.qml.
Singleton {
    readonly property int baseSize: 12
    readonly property int smallest: 9
    readonly property int largest: 20
    readonly property real scale: Math.min(largest,
        Math.max(smallest, Settings.textSize)) / baseSize

    function px(size: real): int {
        return Math.max(1, Math.round(size * scale))
    }

    // Text
    readonly property int captionSize: px(10)
    readonly property int detailSize: px(11)
    readonly property int bodySize: px(12)
    readonly property int titleSize: px(14)
    readonly property int largeSize: px(16)
    readonly property int headlineSize: px(20)

    // Panels
    readonly property int border: 3
    readonly property int padding: px(14)
    readonly property int menuPadding: px(10)
    readonly property int sectionGap: px(14)
    readonly property int contentGap: px(6)
    readonly property int rowPadding: px(10)
    readonly property int rowGap: px(3)

    // Controls
    readonly property int compactRowHeight: px(32)
    readonly property int menuRowHeight: px(40)
    readonly property int rowHeight: px(50)
    readonly property int detailedRowHeight: px(58)
    readonly property int controlHeight: px(28)
    readonly property int iconSize: px(24)

    readonly property int panelWidth: px(380)
    readonly property int pickerWidth: px(300)
    readonly property int menuWidth: px(200)
}
