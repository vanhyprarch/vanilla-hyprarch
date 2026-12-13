pragma ComponentBehavior: Bound

import QtQuick
import qs.common
import qs.services
import qs.widgets

DockPopup {
    Column {
        id: content

        spacing: Style.sectionGap

        // A title and buttons of equal width below it.
        component Choices: Column {
            id: choices

            property alias title: label.text
            required property var options
            required property var current
            property var allowed: value => true

            signal chosen(value: var)

            width: content.width
            spacing: Style.contentGap

            Label {
                id: label

                height: Style.controlHeight
                verticalAlignment: Text.AlignVCenter
            }

            Row {
                id: row

                width: parent.width
                spacing: Style.rowGap

                Repeater {
                    model: choices.options

                    ChoiceButton {
                        required property var modelData

                        width: (row.width - row.spacing * (choices.options.length - 1))
                            / choices.options.length
                        text: modelData[0]
                        selected: choices.current === modelData[1]
                        enabled: choices.allowed(modelData[1])
                        onChosen: choices.chosen(modelData[1])
                    }
                }
            }
        }

        // The time after which a stage begins, in seconds.
        component Stage: Choices {
            required property string stage

            opacity: Idle.caffeine ? 0.6 : 1
            current: Settings.idle[stage]
            allowed: seconds => Idle.allows(stage, seconds)
            onChosen: seconds => Idle.set(stage, seconds)
        }

        Heading { text: "Power & Idle" }

        Separator {}

        Item {
            visible: Battery.present
            width: parent.width
            height: Style.px(42)

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.rowGap

                Label { text: "Battery" }
                Note { text: Battery.description }
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.percent + "%"
                color: Battery.low ? Theme.danger : Theme.text
                font.pixelSize: Style.headlineSize
            }
        }

        ToggleRow {
            text: "Caffeine"
            detail: "Keep computer awake"
            checked: Idle.caffeine
            onToggled: Idle.caffeine = !Idle.caffeine
        }

        Choices {
            title: "Screen saver effect"
            options: [["Color Mix", "colormix"], ["Matrix", "matrix"],
                ["Doom", "doom"], ["Game of Life", "gameoflife"]]
            current: Settings.idle.effect
            onChosen: effect => Settings.idle.effect = effect
        }

        Stage {
            title: "Screensaver"
            stage: "screensaver"
            options: [["Never", 0], ["2 min", 120], ["5 min", 300],
                ["10 min", 600], ["20 min", 1200]]
        }

        Stage {
            title: "Turn off display"
            stage: "display"
            options: [["Never", 0], ["5 min", 300], ["10 min", 600],
                ["20 min", 1200], ["30 min", 1800]]
        }

        Stage {
            title: "Suspend"
            stage: "suspend"
            options: [["Never", 0], ["10 min", 600], ["20 min", 1200],
                ["30 min", 1800], ["1 h", 3600]]
        }

        Separator {}

        Label { text: "Automatic lock" }

        Flow {
            width: parent.width
            spacing: Style.rowGap

            Repeater {
                model: [["None", "none"], ["Screensaver", "screensaver"],
                    ["Display off", "display"], ["Suspend", "suspend"]]

                ChoiceButton {
                    required property var modelData

                    text: modelData[0]
                    selected: Settings.idle.lock === modelData[1]
                    enabled: modelData[1] === "none" || Settings.idle[modelData[1]] > 0
                    onChosen: Settings.idle.lock = modelData[1]
                }
            }
        }
    }
}
