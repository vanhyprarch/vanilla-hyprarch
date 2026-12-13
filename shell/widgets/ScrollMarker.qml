import QtQuick
import qs.common

// Shows how far a Flickable or a list is scrolled. Place it inside the view.
Rectangle {
    required property Flickable view

    readonly property int inset: Style.px(2)
    readonly property real track: view.height - inset * 2
    readonly property real range: view.contentHeight - view.height

    parent: view
    anchors.right: parent.right
    anchors.rightMargin: inset
    y: inset + (track - height)
        * Math.min(1, Math.max(0, (view.contentY - view.originY) / range))
    width: Style.px(3)
    height: Math.max(Style.px(24), track * view.height / view.contentHeight)
    visible: range > 0.5
    color: Theme.muted
}
