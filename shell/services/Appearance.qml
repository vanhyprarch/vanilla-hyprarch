pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

// The wallpaper in use, and the programs outside the shell that follow its
// light or dark mode and its text size. Wallpapers come in two sets, one per
// mode.
Singleton {
    id: root

    readonly property string mode: Settings.darkMode ? "dark" : "light"
    readonly property string folder: Settings.darkMode ? "Dark" : "Light"
    // Next to the shell's own directory.
    readonly property string bundledFolder:
        Quickshell.shellDir.replace(/[^/]+$/, "wallpapers/") + folder
    readonly property string defaultWallpaper:
        bundledFolder + "/Wolkenstein_1_" + mode + ".png"
    readonly property string wallpaper: (Settings.darkMode
        ? Settings.darkWallpaper : Settings.lightWallpaper) || defaultWallpaper

    // "#" and "?" are valid in a file name but mean something else in a URL.
    function url(path: string): string {
        return "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F")
    }

    // What to show in the picker: the images of the project are large and come
    // with a small copy.
    function previewUrl(path: string): string {
        return url(path.startsWith(bundledFolder)
            ? path.replace(/([^/]+)\.png$/, "previews/$1.jpg") : path)
    }

    function choose(path: string): void {
        if (Settings.darkMode)
            Settings.darkWallpaper = path
        else
            Settings.lightWallpaper = path
    }

    Component.onCompleted: apply()
    onModeChanged: apply()

    function apply(): void {
        if (script.running)
            return
        // Passed here and not bound to "command": this runs before bindings
        // see the new mode.
        script.applied = mode
        script.exec(["bash", Quickshell.shellPath("scripts/apply-mode"), mode])
    }

    // Only when it changes, unlike the mode: until then, sizes set by hand in
    // those programs are respected.
    Connections {
        target: Settings

        function onTextSizeChanged(): void {
            Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/apply-text-size"),
                Settings.textSize])
        }
    }

    Process {
        id: script

        property string applied

        // The mode changed again in the meantime.
        onExited: if (applied !== root.mode) root.apply()
    }
}
