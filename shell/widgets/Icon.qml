import QtQuick
import QtQuick.Controls.impl
import qs.common

// One of the line icons in assets/icons, tinted with the text colour.
IconImage {
    required property string icon
    required property int size

    width: size
    height: size
    source: Qt.resolvedUrl("../assets/icons/" + icon + ".svg")
    sourceSize: Qt.size(size, size)
    color: Theme.text
    fillMode: Image.PreserveAspectFit
    mipmap: true
}
