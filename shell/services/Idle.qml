pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

// What happens when nobody touches the computer. hypridle does the waiting; the
// shell only writes its configuration. It is better at it than Quickshell's own
// IdleMonitor, which does not see the requests browsers make during a video.
Singleton {
    id: root

    // Keeps the computer awake until it is switched off or the session ends. It
    // works through an idle inhibitor in Dock.qml and leaves the settings alone.
    property bool caffeine: false

    readonly property list<string> stages: ["screensaver", "display", "suspend"]

    // Each stage has to come after the previous one.
    function allows(stage: string, seconds: int): bool {
        const times = stages.map(name => name === stage ? seconds : Settings.idle[name])
            .filter(time => time > 0)
        return times.every((time, index) => index === 0 || time > times[index - 1])
    }

    function set(stage: string, seconds: int): void {
        Settings.idle[stage] = seconds
        // A stage that never comes cannot lock the screen.
        if (seconds === 0 && Settings.idle.lock === stage)
            Settings.idle.lock = "none"
    }

    readonly property string lockCommand:
        "systemctl --user start vanhyprarch-hyprlock.service"
    readonly property string configuration: {
        const idle = Settings.idle
        const saver = `vanhyprarch-screensaver@${idle.effect}.service`
        const dpms = action => `hyprctl dispatch 'hl.dsp.dpms({ action = "${action}" })'`
        const listener = (timeout, begin, end) => timeout === 0 ? "" :
            `\nlistener {\n    timeout = ${timeout}\n    on-timeout = ${begin}\n`
            + (end ? `    on-resume = ${end}\n` : "") + "}\n"
        // The screensaver stays until the lock screen has been unlocked, see
        // hypridle.conf, so that the desktop never shows through.
        return "# Written by the shell.\n"
            + (idle.lock === "none" ? "\ngeneral {\n    before_sleep_cmd =\n}\n" : "")
            + listener(idle.screensaver, `systemctl --user start ${saver}`,
                idle.lock === "screensaver" ? lockCommand : `systemctl --user stop ${saver}`)
            + listener(idle.display, (idle.lock === "screensaver" || idle.lock === "display"
                ? lockCommand + " && " : "") + dpms("disable"), dpms("enable"))
            + listener(idle.suspend, "systemctl suspend", "")
    }

    Component.onCompleted: write.restart()
    onConfigurationChanged: write.restart()

    // One choice in the panel can change more than one setting.
    Timer {
        id: write

        interval: 300
        onTriggered: {
            if (file.text() === root.configuration)
                return
            file.setText(root.configuration)
            // systemd refuses a sixth restart within ten seconds, which is easy
            // to reach by trying out times, unless the count is reset.
            Quickshell.execDetached(["sh", "-c", "systemctl --user reset-failed "
                + "hypridle.service; systemctl --user restart hypridle.service"])
        }
    }

    FileView {
        id: file

        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state")
            + "/vanhyprarch/hypridle.conf"
        blockLoading: true
        blockWrites: true
        printErrors: false
    }
}
