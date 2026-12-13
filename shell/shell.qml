//@ pragma UseQApplication
//@ pragma IconTheme Papirus
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import "dock"
import "overlays"

ShellRoot {
    // The package restarts the shell once an update is complete.
    Component.onCompleted: Quickshell.watchFiles = false

    // hypr/keyboard.lua takes the layout of the system from here.
    FileView {
        path: "/etc/vconsole.conf"
        watchChanges: true
        onFileChanged: Quickshell.execDetached(["hyprctl", "reload"])
    }

    Variants {
        model: Quickshell.screens

        Background {}
    }

    Variants {
        model: Quickshell.screens

        Dock {
            onLogoClicked: commandCenter.toggle()
            onInfoClicked: shortcuts.toggle()
        }
    }

    BackgroundPicker {
        id: backgroundPicker
    }

    CommandCenter {
        id: commandCenter

        backgroundPicker: backgroundPicker
    }

    Shortcuts {
        id: shortcuts
    }

    // What key bindings can ask for, see hypr/bindings.lua.
    IpcHandler {
        target: "commandCenter"

        function toggle(): void {
            commandCenter.toggle()
        }
    }

    IpcHandler {
        target: "shortcuts"

        function toggle(): void {
            shortcuts.toggle()
        }
    }

    IpcHandler {
        target: "backgroundPicker"

        function toggle(): void {
            backgroundPicker.toggle()
        }
    }

    IpcHandler {
        target: "dictation"

        // Called by scripts/software once the model has been downloaded.
        function useModel(id: string): void {
            Dictation.useModel(id)
        }
    }

    IpcHandler {
        target: "idle"

        function toggleCaffeine(): void {
            Idle.caffeine = !Idle.caffeine
        }
    }
}
