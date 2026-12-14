pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import qs.common
import qs.widgets

// The key bindings with a description, as Hyprland knows them: the user's own
// ones appear too, if they describe themselves as "Category | Action".
Overlay {
    implicitWidth: Math.min(Style.px(900), availableWidth)
    implicitHeight: Math.min(Style.px(900), availableHeight)

    SearchWindow {
        id: viewer

        // One per action, sorted by category: an action can have more than one
        // key combination.
        property var shortcuts: []
        readonly property string words: plain(query)
        readonly property var matches: shortcuts.filter(shortcut => plain(shortcut.category
            + " " + shortcut.action + " " + shortcut.keys.join(" ")).includes(words))
        readonly property real divider: Math.round(rowWidth * 0.43)

        function plain(text: string): string {
            return text.toLowerCase().replace(/[+\s]+/g, " ").trim()
        }

        function keys(bind: var): string {
            const names = {
                "mouse:272": "Mouse Left", "mouse:273": "Mouse Right",
                "mouse_up": "Wheel Up", "mouse_down": "Wheel Down",
                "XF86AudioRaiseVolume": "Volume Up", "XF86AudioLowerVolume": "Volume Down",
                "XF86AudioMute": "Volume Mute", "XF86AudioMicMute": "Microphone Mute",
                "XF86AudioPlay": "Play", "XF86AudioPause": "Pause",
                "XF86AudioNext": "Next", "XF86AudioPrev": "Previous",
                "XF86MonBrightnessUp": "Brightness Up", "XF86MonBrightnessDown": "Brightness Down"
            }
            const modifiers = [[64, "Super"], [4, "Ctrl"], [1, "Shift"], [8, "Alt"]]
                .filter(modifier => bind.modmask & modifier[0]).map(modifier => modifier[1])
            return [...modifiers, names[bind.key] ?? (bind.key
                ? bind.key[0].toUpperCase() + bind.key.slice(1).toLowerCase()
                : "Keycode " + bind.keycode)].join(" + ")
        }

        // A key can do one thing when pressed and another when released.
        function press(bind: var, binds: var): string {
            const both = binds.some(other => other.release && other.key === bind.key
                && other.modmask === bind.modmask)
            return both ? (bind.release ? "Release " : "Press ") : ""
        }

        function read(binds: var): var {
            const result = []
            for (const bind of binds.filter(bind => bind.has_description)) {
                const parts = bind.description.split("|").map(part => part.trim())
                const action = parts.pop()
                const category = parts[0] ?? "Other"
                const shown = press(bind, binds) + keys(bind)
                const known = result.find(shortcut =>
                    shortcut.category === category && shortcut.action === action)
                if (!known)
                    result.push({ category, action, keys: [shown] })
                else if (!known.keys.includes(shown))
                    known.keys.push(shown)
            }
            // By category, otherwise in the order of hypr/bindings.lua: sort() would
            // not keep it.
            const categories = [...new Set(result.map(shortcut => shortcut.category))]
            return [].concat(...categories.map(category =>
                result.filter(shortcut => shortcut.category === category)))
        }

        title: "Keyboard shortcuts"
        placeholder: "Search shortcuts"
        empty: "No matching shortcuts"
        footer: matches.length + " shortcuts"
        spacing: 0
        model: matches
        onBack: Popups.close()

        Process {
            command: ["hyprctl", "binds", "-j"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: viewer.shortcuts = viewer.read(JSON.parse(text))
            }
        }

        // The line between the two columns.
        component Divider: Rectangle {
            x: viewer.divider
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: parent.height - Style.px(16)
            color: Theme.separator
        }

        component Cell: Text {
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            color: Theme.text
            elide: Text.ElideRight
        }

        heading: Item {
            width: viewer.rowWidth
            height: Style.compactRowHeight

            Cell {
                x: Style.px(14)
                text: "Action"
                color: Theme.muted
                font.pixelSize: Style.bodySize
                font.weight: Font.DemiBold
            }

            Divider {}

            Cell {
                x: viewer.divider + Style.px(16)
                text: "Shortcut"
                color: Theme.muted
                font.pixelSize: Style.bodySize
                font.weight: Font.DemiBold
            }

            Separator { anchors.bottom: parent.bottom }
        }

        delegate: Column {
            id: entry

            required property int index
            required property var modelData
            readonly property bool first: index === 0
                || viewer.matches[index - 1]?.category !== modelData.category

            width: viewer.rowWidth

            Item {
                visible: entry.first
                width: parent.width
                height: Style.px(entry.index === 0 ? 36 : 48)

                Text {
                    x: Style.px(4)
                    anchors.bottom: parent.bottom
                    height: Style.px(36)
                    text: entry.modelData.category
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.pixelSize: Style.largeSize
                    font.weight: Font.Bold
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Rectangle {
                width: parent.width
                height: Style.rowHeight
                color: entry.index === viewer.current ? Theme.active
                    : mouse.containsMouse ? Theme.hover : "transparent"

                Cell {
                    x: Style.px(14)
                    width: viewer.divider - Style.px(28)
                    text: entry.modelData.action
                    font.pixelSize: Style.largeSize
                    font.weight: Font.Medium
                }

                Divider {}

                Cell {
                    x: viewer.divider + Style.px(16)
                    width: parent.width - x - Style.px(14)
                    text: entry.modelData.keys.join("   •   ")
                    opacity: 0.82
                    font.pixelSize: Style.largeSize
                }

                Separator {
                    x: Style.px(8)
                    width: parent.width - Style.px(16)
                    anchors.bottom: parent.bottom
                }

                MouseArea {
                    id: mouse

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: viewer.current = entry.index
                }
            }
        }
    }
}
