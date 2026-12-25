import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

// The wallpaper. Drawn here rather than by hyprpaper so that a new one can fade
// in over the old one: hyprpaper removes the old image before loading the next.
PanelWindow {
    id: root

    required property var modelData
    readonly property string wallpaper: Appearance.wallpaperOf(modelData.name)

    screen: modelData
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    // Black until the first wallpaper, as at the end of the login screen.
    color: shown.status === Image.Ready ? Theme.background : "#000000"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "vanhyprarch-background"

    component Wallpaper: Image {
        anchors.fill: parent
        sourceSize: Qt.size(Math.round(width * Screen.devicePixelRatio),
            Math.round(height * Screen.devicePixelRatio))
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Wallpaper {
        id: shown

        // The next image has served its purpose once this one shows the same.
        onStatusChanged: if (status === Image.Ready) next.opacity = 0
    }

    Wallpaper {
        id: next

        // A wallpaper that was deleted or cannot be read.
        property string broken: ""

        source: Appearance.url(root.wallpaper === broken
            ? Appearance.defaultWallpaper : root.wallpaper)
        opacity: 0
        onStatusChanged: {
            if (status === Image.Ready && shown.status !== Image.Ready) {
                // The first one at once: after the login the monitor may still be
                // dark for a moment, which would hide a fade.
                opacity = 1
                shown.source = source
            } else if (status === Image.Ready) {
                fade.restart()
            } else if (status === Image.Error) {
                broken = root.wallpaper
            }
        }

        NumberAnimation on opacity {
            id: fade

            running: false
            from: 0
            to: 1
            duration: 400
            easing.type: Easing.InOutQuad
            onFinished: shown.source = next.source
        }
    }
}
