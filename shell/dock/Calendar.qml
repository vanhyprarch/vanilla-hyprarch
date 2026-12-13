pragma ComponentBehavior: Bound

import QtQuick
import qs.common
import qs.widgets

// Written by hand because Qt's MonthGrid always starts with days of the
// previous month, leaving an empty row above months that begin on a Monday.
DockPopup {
    id: root

    required property date today
    readonly property int cell: Style.px(30)
    readonly property int gap: Style.px(3)

    panelWidth: Style.padding * 2 + cell * 7 + gap * 6

    Column {
        id: content

        property int offset: 0
        readonly property date month:
            new Date(root.today.getFullYear(), root.today.getMonth() + offset, 1)
        readonly property int days:
            new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()
        // Cells before the first day, with weeks starting on Monday.
        readonly property int skipped: (month.getDay() + 6) % 7

        spacing: Style.contentGap

        component Arrow: TextButton {
            implicitWidth: Style.px(30)
            implicitHeight: Style.px(30)
        }

        Item {
            width: parent.width
            height: Style.px(30)

            Arrow {
                text: "‹"
                onClicked: content.offset--
            }

            Text {
                anchors.centerIn: parent
                text: Qt.formatDateTime(content.month, "MMMM yyyy")
                color: Theme.text
                font.pixelSize: Style.titleSize
                font.weight: Font.Bold
            }

            Arrow {
                anchors.right: parent.right
                text: "›"
                onClicked: content.offset++
            }
        }

        Row {
            spacing: root.gap

            Repeater {
                model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

                Text {
                    required property string modelData

                    width: root.cell
                    height: Style.px(22)
                    text: modelData
                    color: Theme.muted
                    font.pixelSize: Style.captionSize
                    font.weight: Font.Bold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        Grid {
            columns: 7
            columnSpacing: root.gap

            Repeater {
                // Always six weeks, so that the panel keeps its height.
                model: 42

                Rectangle {
                    id: day

                    required property int index
                    readonly property int number: index - content.skipped + 1
                    readonly property bool isToday: content.offset === 0
                        && number === root.today.getDate()

                    width: root.cell
                    height: root.cell
                    color: isToday ? Theme.active : "transparent"

                    Text {
                        anchors.centerIn: parent
                        visible: day.number >= 1 && day.number <= content.days
                        text: day.number
                        color: Theme.text
                        font.pixelSize: Style.bodySize
                        font.weight: day.isToday ? Font.Medium : Font.Normal
                    }
                }
            }
        }
    }
}
