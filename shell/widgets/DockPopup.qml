import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

// A panel next to the dock. Its content exists only while it is open, so every
// opening starts from a clean state.
//
// This is a layer surface and not a PopupWindow: two popups that both take the
// focus move and close each other.
PanelWindow {
    id: root

    required property var dock
    required property Item anchorItem
    property int panelWidth: Style.panelWidth
    property int padding: Style.padding
    // Menus hang from the top of their button; panels stand on its bottom edge.
    property bool hanging: false
    default property Component content

    readonly property bool open: Popups.current === root
    readonly property int inset: dock.px(12)
    // Where it opened. It stays there, even if the dock changes size below it.
    property int anchorLeft: 0
    property int anchorTop: 0
    property int anchorBottom: 0

    function toggle(): void {
        anchorLeft = dock.width + dock.px(9)
        anchorTop = anchorItem.mapToItem(null, 0, 0).y
        anchorBottom = anchorTop + anchorItem.height + dock.px(2)
        Popups.toggle(root)
    }

    screen: dock.screen
    visible: open
    color: "transparent"
    focusable: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "vanhyprarch-dock-popup"

    anchors.top: true
    anchors.left: true
    margins.left: anchorLeft
    margins.top: Math.max(inset, Math.min(screen.height - height - inset,
        hanging ? anchorTop - 4 : anchorBottom - height))
    implicitWidth: panelWidth
    implicitHeight: Math.min(screen.height - inset * 2,
        panel.contentHeight + padding * 2)

    Panel {
        id: panel

        anchors.fill: parent
        padding: root.padding

        Loader {
            width: parent.width
            active: root.open
            sourceComponent: root.content
            focus: true
        }
    }
}
