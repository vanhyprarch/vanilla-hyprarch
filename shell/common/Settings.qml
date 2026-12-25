pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Everything the user chooses in the panels, kept in one JSON file. The values
// below are the defaults of a fresh installation.
Singleton {
    id: root

    readonly property string directory: (Quickshell.env("XDG_CONFIG_HOME")
        || Quickshell.env("HOME") + "/.config") + "/vanhyprarch"

    property alias darkMode: values.darkMode
    property alias lightWallpaper: values.lightWallpaper
    property alias darkWallpaper: values.darkWallpaper
    property alias monitorWallpapers: values.monitorWallpapers
    property alias loginWallpaper: values.loginWallpaper
    property alias lockWallpapers: values.lockWallpapers
    property alias textSize: values.textSize
    property alias dockScale: values.dockScale
    property alias launchers: values.launchers
    property alias idle: values.idle
    property alias dictation: values.dictation

    // Wait for the file now: otherwise the first frame uses the defaults and
    // the dock flashes in the wrong colours.
    Component.onCompleted: file.waitForJob()

    FileView {
        id: file

        // A file broken by hand is left alone: the shell runs on the defaults
        // and does not write until the file is readable again.
        property bool readable: true

        path: root.directory + "/settings.json"
        blockLoading: true
        // Asynchronous writes lose a change made while the previous one is
        // still being saved. This file takes about 5 ms.
        blockWrites: true
        printErrors: false
        watchChanges: true

        // Edited by hand. Waiting keeps a click from landing halfway through.
        onFileChanged: {
            reload()
            waitForJob()
        }
        onLoaded: {
            try {
                JSON.parse(text())
                readable = true
            } catch (error) {
                readable = false
                console.warn("Ignoring unreadable settings: " + path)
            }
        }
        onAdapterUpdated: if (readable) writeAdapter()

        JsonAdapter {
            id: values

            property bool darkMode: false
            // Full paths; empty means the first one of the project.
            property string lightWallpaper: ""
            property string darkWallpaper: ""
            // Those chosen for one monitor: { "DP-1 dark": path }.
            property var monitorWallpapers: ({})
            // The picture last copied for the login and lock screens, see
            // services/Appearance.qml.
            property string loginWallpaper: ""
            // Those of the lock screen beside the primary monitor: { "DP-2": path }.
            property var lockWallpapers: ({})
            property int textSize: 12
            // Relative to the size that suits the screen, see dock/Dock.qml.
            property real dockScale: 1
            property list<string> launchers: ["firefox", "foot", "thunar",
                "io.github.kolunmi.Bazaar"]
            // See services/Idle.qml.
            property JsonObject idle: JsonObject {
                // Seconds without input; 0 means never.
                property int screensaver: 300
                property int display: 600
                property int suspend: 1200
                // "none" or the name of the stage that locks the screen.
                property string lock: "display"
                property string effect: "colormix"
            }
            // See services/Dictation.qml.
            property JsonObject dictation: JsonObject {
                property string model: "small.en"
                // At most three; none means any.
                property list<string> languages: ["en"]
                // Seconds.
                property int longest: 120
            }
        }
    }
}
