pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Pipewire
import qs.common
import qs.widgets

DockPopup {
    Column {
        id: content

        spacing: Style.sectionGap

        // Devices of one direction, with the volume of the one in use.
        component Section: Column {
            id: section

            required property string title
            required property PwNode current
            required property bool output
            readonly property PwNodeAudio audio: current?.audio ?? null
            readonly property var devices: Pipewire.nodes.values.filter(node =>
                node.audio && !node.isStream && node.isSink === output)

            signal chosen(node: PwNode)

            width: content.width
            spacing: Style.contentGap

            // Volume and mute are only updated for tracked nodes.
            PwObjectTracker {
                objects: [section.current]
            }

            ValueRow {
                text: section.title
                value: section.audio ? Math.round(volume.value * 100) + "%" : "—"
            }

            Column {
                width: parent.width
                spacing: Style.rowGap

                Repeater {
                    model: section.devices

                    ActionRow {
                        required property PwNode modelData

                        width: parent.width
                        height: Style.compactRowHeight
                        text: modelData?.nickname || modelData?.description || modelData?.name || ""
                        textSize: Style.bodySize
                        weight: selected ? Font.Medium : Font.Normal
                        selected: modelData !== null && modelData === section.current
                        onActivated: section.chosen(modelData)
                    }
                }

                Note {
                    visible: section.devices.length === 0
                    text: section.output ? "No output" : "No input"
                }
            }

            Slider {
                id: volume

                // Never above 100%, where the sound gets distorted.
                value: Math.min(1, section.audio?.volume ?? 0)
                enabled: section.audio !== null
                onMoved: value => section.audio.volume = value
            }

            ToggleRow {
                height: Style.compactRowHeight
                status: checked ? "Muted" : "Enabled"
                checked: section.audio?.muted ?? false
                enabled: section.audio !== null
                onToggled: section.audio.muted = !checked
            }
        }

        Heading { text: "Audio" }

        Separator {}

        Section {
            title: "Output"
            output: true
            current: Pipewire.defaultAudioSink
            onChosen: node => Pipewire.preferredDefaultAudioSink = node
        }

        Separator {}

        Section {
            title: "Input"
            output: false
            current: Pipewire.defaultAudioSource
            onChosen: node => Pipewire.preferredDefaultAudioSource = node
        }
    }
}
