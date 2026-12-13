import QtQuick
import Quickshell

// An icon from the icon theme, with a fallback for programs that have none.
Image {
    required property string icon
    required property int size
    readonly property string fallback: "application-x-executable"

    width: size
    height: size
    source: Quickshell.iconPath(icon || fallback, fallback)
    sourceSize: Qt.size(size, size)
    fillMode: Image.PreserveAspectFit
    mipmap: true
}
