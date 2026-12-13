import QtQuick
import Quickshell
import qs.common

// An icon from the icon theme, with a fallback for what has none.
Image {
    required property string icon
    required property int size
    property string fallback: "application-x-executable"
    // Icons of actions have a single colour, so there is a set for light
    // backgrounds and one for dark ones.
    property bool action: false

    width: size
    height: size
    source: action ? "file:///usr/share/icons/Papirus" + (Theme.dark ? "-Dark" : "")
            + "/24x24/actions/" + icon + ".svg"
        : Quickshell.iconPath(icon || fallback, fallback)
    sourceSize: Qt.size(size, size)
    fillMode: Image.PreserveAspectFit
    mipmap: true
}
