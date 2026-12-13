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

    Variants {
        model: Quickshell.screens

        Background {}
    }

    Variants {
        model: Quickshell.screens

        Dock {}
    }

    BackgroundPicker {
        id: backgroundPicker
    }

    // What key bindings can ask for, see hypr/bindings.lua.
    IpcHandler {
        target: "backgroundPicker"

        function toggle(): void {
            backgroundPicker.toggle()
        }
    }

    IpcHandler {
        target: "idle"

        function toggleCaffeine(): void {
            Idle.caffeine = !Idle.caffeine
        }
    }
}
