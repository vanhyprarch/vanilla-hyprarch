import QtQuick
import qs.common

// What the centred windows with a list have in common: a title, the way back, a
// search field and rows that the arrow keys go through.
FocusScope {
    id: root

    property string title
    property string backLabel: "Close"
    property bool searchable: true
    property alias placeholder: field.placeholder
    property alias query: field.text
    // Between the field and the list.
    property alias heading: heading.data
    property alias model: list.model
    property alias delegate: list.delegate
    property alias spacing: list.spacing
    readonly property real rowWidth: list.width - Style.px(6)
    // Instead of the rows, when there are none.
    property string empty
    property string footer

    // The row chosen with the keyboard.
    property int current: 0

    signal back()
    signal activated(index: int)

    function move(step: int, wrap: bool): void {
        if (list.count === 0)
            return
        const next = current + step
        current = wrap ? (next + list.count) % list.count
            : Math.max(0, Math.min(list.count - 1, next))
        list.positionViewAtIndex(current, ListView.Contain)
    }

    function takeFocus(): void {
        if (searchable)
            field.forceActiveFocus()
        else
            list.forceActiveFocus()
    }

    Component.onCompleted: takeFocus()
    onSearchableChanged: takeFocus()
    onQueryChanged: {
        current = 0
        list.positionViewAtBeginning()
    }

    Keys.onUpPressed: move(-1, true)
    Keys.onDownPressed: move(1, true)
    Keys.onPressed: event => {
        const page = Math.max(1, Math.floor(list.height / Style.detailedRowHeight) - 1)
        if (event.key === Qt.Key_PageUp)
            move(-page, false)
        else if (event.key === Qt.Key_PageDown)
            move(page, false)
        else
            return
        event.accepted = true
    }
    Keys.onReturnPressed: if (current < list.count) activated(current)
    Keys.onEnterPressed: if (current < list.count) activated(current)
    Keys.onEscapePressed: back()

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.width: Style.border
        border.color: Theme.outline
    }

    Item {
        anchors.fill: parent
        anchors.margins: Style.px(18)

        Text {
            id: title

            anchors.left: parent.left
            anchors.right: way.left
            height: Style.px(34)
            text: root.title
            color: Theme.text
            font.pixelSize: Style.headlineSize
            font.weight: Font.DemiBold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Rectangle {
            id: way

            anchors.right: parent.right
            width: wayLabel.width + Style.rowPadding * 2
            height: title.height
            color: wayMouse.pressed ? Theme.pressed
                : wayMouse.containsMouse ? Theme.hover : "transparent"

            Note {
                id: wayLabel

                anchors.centerIn: parent
                text: root.backLabel + " · Esc"
                color: wayMouse.containsMouse ? Theme.text : Theme.muted
            }

            MouseArea {
                id: wayMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.back()
            }
        }

        TextField {
            id: field

            anchors.top: title.bottom
            anchors.topMargin: Style.contentGap
            visible: root.searchable
            height: visible ? Style.px(44) : 0
            textSize: Style.largeSize
            onCancelled: root.back()
        }

        Item {
            id: heading

            anchors.top: field.bottom
            anchors.topMargin: Style.sectionGap
            width: root.rowWidth
            height: childrenRect.height
        }

        ListView {
            id: list

            anchors.top: heading.bottom
            anchors.bottom: footer.top
            anchors.topMargin: Style.contentGap
            anchors.bottomMargin: Style.contentGap
            width: parent.width
            spacing: Style.rowGap
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            // It would take the arrow keys for itself.
            keyNavigationEnabled: false
            onCountChanged: root.current = Math.max(0, Math.min(root.current, count - 1))
            // New rows start from the top, even if only one of them changed.
            onModelChanged: Qt.callLater(() =>
                list.positionViewAtIndex(root.current, ListView.Contain))

            ScrollMarker {
                view: list
            }
        }

        Text {
            anchors.fill: list
            visible: list.count === 0
            text: root.empty
            color: Theme.muted
            font.pixelSize: Style.largeSize
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
        }

        Text {
            id: footer

            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Style.px(16)
            text: root.footer
            color: Theme.muted
            font.pixelSize: Style.captionSize
            verticalAlignment: Text.AlignVCenter
        }
    }
}
