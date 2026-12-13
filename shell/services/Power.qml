pragma Singleton

import QtQuick
import Quickshell
import qs.common

// Shared by the dock's power menu and the command center.
Singleton {
    readonly property list<var> actions: [
        { label: "Lock", icon: "system-lock-screen", keywords: "screen session",
            command: ["systemctl", "--user", "start", "vanhyprarch-hyprlock.service"] },
        { label: "Suspend", icon: "system-suspend", keywords: "sleep",
            command: ["systemctl", "suspend"] },
        { label: "Logout", icon: "system-log-out", keywords: "log out sign out session",
            command: ["hyprshutdown"], confirm: true },
        { label: "Reboot", icon: "system-reboot", keywords: "restart",
            command: ["systemctl", "reboot"], confirm: true },
        { label: "Power off", icon: "system-shutdown", keywords: "poweroff shutdown shut down",
            command: ["systemctl", "poweroff"], confirm: true }
    ]

    function run(action: var): void {
        Popups.close()
        Session.run(action.command, "")
    }
}
