import QtQuick
import qs.common

// The outlined surface of popups and overlays. Its content scrolls when it
// does not fit.
Rectangle {
    id: root

    property int padding: Style.padding
    readonly property real contentHeight: body.childrenRect.height
    default property alias content: body.data

    color: Theme.background
    border.width: Style.border
    border.color: Theme.outline

    Flickable {
        id: viewport

        anchors.fill: parent
        anchors.margins: root.padding
        contentHeight: root.contentHeight
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Item {
            id: body

            // Never let this depend on whether the content overflows: wrapping
            // text would change the height, which would change the width again.
            width: viewport.width
        }

        ScrollMarker {
            view: viewport
        }
    }
}
