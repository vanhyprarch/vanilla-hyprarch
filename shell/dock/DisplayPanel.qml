pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import qs.common
import qs.services
import qs.widgets

DockPopup {
    id: root

    required property ScreenBrightness brightness

    Column {
        spacing: Style.sectionGap

        Heading { text: "Display" }

        Note {
            width: parent.width
            text: (Hyprland.monitorFor(root.screen)?.description || root.screen.model)
                + " · " + root.screen.name
            elide: Text.ElideRight
        }

        Separator {}

        Column {
            id: textSize

            // Applied on release: the panel itself changes size with the text.
            property int chosen: Settings.textSize

            width: parent.width

            ValueRow {
                text: "Text size"
                value: textSize.chosen + " px"
            }

            Slider {
                readonly property int range: Style.largest - Style.smallest

                steps: range + 1
                value: (textSize.chosen - Style.smallest) / range
                onMoved: value => textSize.chosen = Style.smallest + Math.round(value * range)
                onReleased: Settings.textSize = textSize.chosen
            }
        }

        Column {
            width: parent.width
            enabled: root.brightness.percent > 0

            ValueRow {
                text: "Brightness"
                value: parent.enabled ? root.brightness.percent + "%" : "Unavailable"
            }

            // From 1%: at zero some panels go dark altogether.
            Slider {
                value: Math.max(0, root.brightness.percent - 1) / 99
                onMoved: value => root.brightness.set(1 + Math.round(value * 99))
            }
        }

        Separator {}

        TextButton {
            width: parent.width
            text: "Resolution and scale"
            onClicked: {
                Popups.close()
                Session.run(["nwg-displays"], "")
            }
        }
    }
}
