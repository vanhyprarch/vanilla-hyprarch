//@ pragma UseQApplication
//@ pragma IconTheme Papirus
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

import QtQuick
import Quickshell
import "dock"

ShellRoot {
    // The package restarts the shell once an update is complete.
    Component.onCompleted: Quickshell.watchFiles = false

    Variants {
        model: Quickshell.screens

        Dock {}
    }
}
