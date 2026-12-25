pragma ComponentBehavior: Bound

import Qt.labs.folderlistmodel
import QtCore
import QtQuick
import qs.common
import qs.services
import qs.widgets

// The wallpapers of the current mode, for the monitor in use, or those of the
// login and lock screens, as a fan of cards: the arrow keys or a click move
// through them, Enter or a second click picks one.
Overlay {
    id: root

    property bool login: false
    readonly property string monitor: screen?.name ?? ""
    readonly property string applied: login ? Appearance.loginWallpaperOf(monitor)
        : Appearance.wallpaperOf(monitor)

    // Size and distance from the centre of the cards next to the current one,
    // relative to its width.
    readonly property list<real> scales: [1, 0.76, 0.58]
    readonly property list<real> offsets: [0, 0.40, 0.655]
    readonly property int cardWidth: Math.min(Style.px(952),
        (implicitWidth - Style.px(48)) / (offsets[2] * 2 + scales[2]),
        (implicitHeight - Style.px(64)) * 16 / 9)

    implicitWidth: Math.min(Style.px(1856), availableWidth)
    implicitHeight: Math.min(Style.px(600), availableHeight)

    FocusScope {
        id: fan

        property int current: 0
        // Those of the project first, then the user's own.
        readonly property var paths: bundled.paths.concat(personal.paths)

        function move(step: int): void {
            current = (current + step + paths.length) % paths.length
        }

        function pick(): void {
            if (root.login)
                Appearance.chooseLogin(paths[current], root.monitor)
            else
                Appearance.choose(paths[current], root.monitor)
            Popups.close()
        }

        focus: true
        // Start from the wallpaper in use.
        onPathsChanged: current = Math.max(0, paths.indexOf(root.applied))

        Keys.onLeftPressed: move(-1)
        Keys.onRightPressed: move(1)
        Keys.onReturnPressed: pick()
        Keys.onEnterPressed: pick()
        Keys.onEscapePressed: Popups.close()

        component Folder: FolderListModel {
            readonly property var paths: {
                const result = []
                for (let index = 0; index < count; index++)
                    result.push(get(index, "filePath"))
                return result.sort((a, b) =>
                    a.localeCompare(b, undefined, { numeric: true }))
            }

            nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
            caseSensitive: false
            showDirs: false
        }

        Folder {
            id: bundled

            folder: Appearance.url(root.login ? Appearance.loginFolder : Appearance.bundledFolder)
        }

        Folder {
            id: personal

            folder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
                + "/Wallpapers/" + (root.login ? "Login" : Appearance.folder)
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Popups.close()
        }

        Repeater {
            model: fan.paths

            Rectangle {
                id: card

                required property int index
                required property string modelData
                readonly property int step: index - fan.current
                readonly property int distance: Math.abs(step)
                readonly property bool isCurrent: step === 0
                readonly property bool applied: modelData === root.applied

                visible: distance <= 2
                // Appear with the picture, not before it.
                opacity: preview.status === Image.Ready
                    || preview.status === Image.Error ? 1 : 0
                z: -distance
                width: Math.round(root.cardWidth * (root.scales[distance] ?? 0))
                height: Math.round(width * 9 / 16)
                x: Math.round((fan.width - width) / 2 + Math.sign(step)
                    * root.cardWidth * (root.offsets[distance] ?? 0))
                y: Math.round((fan.height - height) / 2)
                color: Theme.surface
                border.width: isCurrent ? 3 : 1
                border.color: isCurrent ? Theme.knob
                    : applied ? Theme.focus : Theme.outline

                Behavior on opacity {
                    NumberAnimation { duration: 120 }
                }

                Image {
                    id: preview

                    anchors.fill: parent
                    anchors.margins: card.border.width
                    source: card.visible ? Appearance.previewUrl(card.modelData) : ""
                    sourceSize: Qt.size(root.cardWidth, root.cardWidth * 9 / 16)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Text {
                    anchors.centerIn: parent
                    visible: preview.status === Image.Error
                    text: "Preview unavailable"
                    color: Theme.muted
                    font.pixelSize: Style.detailSize
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: Style.px(10)
                    visible: card.applied
                    width: label.width + Style.px(10)
                    height: label.height + Style.px(6)
                    color: Theme.hover

                    Text {
                        id: label

                        anchors.centerIn: parent
                        text: "Applied"
                        color: Theme.text
                        font.pixelSize: Style.captionSize
                        font.weight: Font.DemiBold
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (card.isCurrent)
                            fan.pick()
                        else
                            fan.current = card.index
                    }
                }
            }
        }
    }
}
