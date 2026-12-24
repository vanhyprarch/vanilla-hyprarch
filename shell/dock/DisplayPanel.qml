pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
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

        // In pixels of this screen; the others change in proportion.
        Stepper {
            function resize(step: int): void {
                const scale = (root.dock.width + step) / (56 * root.dock.naturalUnit)
                Settings.dockScale = Math.max(root.dock.smallest,
                    Math.min(root.dock.largest, scale))
            }

            text: "Dock size"
            value: root.dock.width + " px"
            canDecrease: Settings.dockScale > root.dock.smallest
            canIncrease: Settings.dockScale < root.dock.largest
            onDecreased: resize(-2)
            onIncreased: resize(2)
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

        // Where the login and lock screens and the pointer appear.
        Column {
            width: parent.width
            spacing: Style.contentGap
            visible: Quickshell.screens.length > 1

            Label { text: "Primary monitor" }

            Flow {
                width: parent.width
                spacing: Style.rowGap

                Repeater {
                    model: Quickshell.screens

                    ChoiceButton {
                        required property var modelData

                        text: modelData.name
                        selected: Appearance.primaryMonitor === modelData.name
                        onChosen: Appearance.choosePrimary(modelData.name)
                    }
                }
            }
        }

        TextButton {
            width: parent.width
            text: "Resolution and scale"
            onClicked: {
                Popups.close()
                Session.run(["nwg-displays"])
            }
        }
    }
}
