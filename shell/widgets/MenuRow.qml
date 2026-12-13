import qs.common

// The compact row of the small menus.
ActionRow {
    width: parent ? parent.width : 0
    implicitHeight: Style.menuRowHeight
    textSize: Style.bodySize
}
