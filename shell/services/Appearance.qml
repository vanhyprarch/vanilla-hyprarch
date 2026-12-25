pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.common

// The wallpapers in use, and the programs outside the shell that follow its
// light or dark mode and its text size. Wallpapers come in two sets, one per
// mode. A third one is for the login and lock screens.
Singleton {
    id: root

    readonly property string mode: Settings.darkMode ? "dark" : "light"
    readonly property string folder: Settings.darkMode ? "Dark" : "Light"
    // Next to the shell's own directory.
    readonly property string bundledRoot: Quickshell.shellDir.replace(/[^/]+$/, "wallpapers/")
    readonly property string bundledFolder: bundledRoot + folder
    readonly property string defaultWallpaper:
        bundledFolder + "/Wolkenstein_1_" + mode + ".png"
    // Of the monitors without one of their own.
    readonly property string wallpaper: (Settings.darkMode
        ? Settings.darkWallpaper : Settings.lightWallpaper) || defaultWallpaper

    readonly property string loginFolder: bundledRoot + "Login"
    readonly property string loginWallpaper:
        Settings.loginWallpaper || loginFolder + "/Wolkenstein_1_login.png"

    // "#" and "?" are valid in a file name but mean something else in a URL.
    function url(path: string): string {
        return "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F")
    }

    // What to show in the picker: the images of the project are large and come
    // with a small copy.
    function previewUrl(path: string): string {
        return url(path.startsWith(bundledRoot)
            ? path.replace(/([^/]+)\.png$/, "previews/$1.jpg") : path)
    }

    function wallpaperOf(monitor: string): string {
        return Settings.monitorWallpapers[monitor + " " + mode] || wallpaper
    }

    // For that monitor only, once there has been more than one.
    function choose(path: string, monitor: string): void {
        const key = monitor + " " + mode
        if (Quickshell.screens.length > 1 || Settings.monitorWallpapers[key])
            Settings.monitorWallpapers =
                Object.assign({}, Settings.monitorWallpapers, { [key]: path })
        else if (Settings.darkMode)
            Settings.darkWallpaper = path
        else
            Settings.lightWallpaper = path
    }

    // Beside the primary one: no login there, and only a picture when locked.
    function secondary(monitor: string): bool {
        return monitor !== primaryMonitor
            && Quickshell.screens.some(screen => screen.name === primaryMonitor)
    }

    function loginWallpaperOf(monitor: string): string {
        return secondary(monitor) && Settings.lockWallpapers[monitor] || loginWallpaper
    }

    // The login screen runs as another user, who cannot read the home: it and
    // the lock screen take a copy, see systemd/tmpfiles.conf. Replaced in one
    // step, so that neither finds half a picture. A secondary monitor has its
    // own, for the lock screen only.
    function chooseLogin(path: string, monitor: string): void {
        copy.path = path
        copy.monitor = secondary(monitor) ? monitor : ""
        copy.exec(["sh", "-c", 'cp -- "$1" "$2/.$3.new" && mv -f -- "$2/.$3.new" "$2/$3"', "sh", path,
            ...(copy.monitor ? [lockScreen.directory, "lock-" + monitor]
                : ["/var/lib/vanhyprarch/login", "background"])])
    }

    // The name of the monitor for the login and lock screens and for the pointer,
    // empty until it is chosen. For the whole computer, so it is kept there only, see
    // hypr/primary.lua.
    readonly property string primaryMonitor: primary.text().trim()

    function choosePrimary(name: string): void {
        primary.setText(name + "\n")
    }

    FileView {
        id: primary

        path: "/var/lib/vanhyprarch/login/monitor"
        blockLoading: true
        // Missing until the first choice.
        printErrors: false
        onSaveFailed: {
            reload()
            Quickshell.execDetached(["notify-send", "--app-name=Vanilla HyprArch",
                "--icon=dialog-error", "Primary monitor",
                "The choice could not be saved. Only administrators can change it."])
        }
    }

    // The parts of the lock screen measured in pixels, see xdg/hypr/hyprlock.conf:
    // the sizes of the login screen, which follow the height of the monitor.
    // hyprlock 0.9.8 draws no SVG as an image, hence assets/logo.png, made with
    // rsvg-convert -w 512 -h 512 logo.svg -o logo.png. Only on the primary monitor,
    // and the background alone on the others; everywhere when it is missing.
    GeneratedFile {
        id: lockScreen

        name: "hyprlock.conf"
        // hyprlock reads it each time it starts.
        reload: "true"
        contents: "# Written by the shell.\n" + displays.list.filter(monitor =>
            root.secondary(monitor.name) && Settings.lockWallpapers[monitor.name]).map(monitor => `
background {
    monitor = ${monitor.name}
    path = ${directory}/lock-${monitor.name}
    # Without the picture, the one below shows.
    color = rgba(00000000)
}
`).join("") + displays.withField.map(monitor => {
            const unit = Math.min(monitor.width, monitor.height) / 1080
            const px = size => Math.max(1, Math.round(size * unit))
            return `
image {
    monitor = ${monitor.name}
    path = ${Quickshell.shellPath("assets/logo.png")}
    size = ${px(108)}
    rounding = 0
    border_size = 0
    position = 0, ${px(52.5)}
    halign = center
    valign = center
}

input-field {
    monitor = ${monitor.name}
    size = ${px(252)}, ${px(28)}
    position = 0, -${px(44.5)}
    halign = center
    valign = center
    rounding = 0
    outline_thickness = ${px(1)}
    inner_color = rgba(0000008c)
    outer_color = rgb(f17902)
    # While the password is being checked, and when it is wrong.
    check_color = rgb(a69d94)
    fail_color = rgb(b3263e)
    font_color = rgb(ede6de)
    dots_center = false
    dots_size = 0.25
    dots_spacing = 0.3
    fade_on_empty = false
    placeholder_text =
    # The message goes below, where there is room for it.
    fail_text =
}

label {
    monitor = ${monitor.name}
    text = $FAIL
    color = rgb(d46a76)
    # In points: 13 pixels, as at the login.
    font_size = ${px(13 * 0.75)}
    position = 0, -${px(77)}
    halign = center
    valign = center
}
`
        }).join("")
    }

    // Their size in pixels. Quickshell has only the size after scaling, and
    // with it a scale rounded up: 2 for 1.25.
    Process {
        id: displays

        property var list: []
        readonly property var withField: {
            const primary = list.filter(monitor => monitor.name === root.primaryMonitor)
            return primary.length > 0 ? primary : list
        }

        command: ["hyprctl", "monitors", "-j"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    displays.list = JSON.parse(text)
                } catch (error) {
                    console.warn("Unreadable list of monitors: " + error)
                }
            }
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event): void {
            if (["monitoradded", "monitorremoved", "configreloaded"].includes(event.name))
                displays.running = true
        }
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
        id: copy

        property string path
        property string monitor

        onExited: exitCode => {
            if (exitCode === 0 && monitor)
                Settings.lockWallpapers =
                    Object.assign({}, Settings.lockWallpapers, { [monitor]: path })
            else if (exitCode === 0)
                Settings.loginWallpaper = path
            else
                Quickshell.execDetached(["notify-send", "--app-name=Vanilla HyprArch",
                    "--icon=dialog-error", "Login and lock screen",
                    "The picture could not be copied."
                        + (monitor ? "" : " Only administrators can change it.")])
        }
    }

    Process {
        id: script

        property string applied

        // The mode changed again in the meantime.
        onExited: if (applied !== root.mode) root.apply()
    }
}
