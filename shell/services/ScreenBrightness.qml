import QtQuick
import Quickshell
import Quickshell.Io

// The brightness of one screen, see scripts/brightness. It belongs to the dock
// and not to the panel, which can be closed while a change is still on its way.
Scope {
    id: root

    // The name of the connector, like "eDP-1".
    required property string output
    // 0 if the screen does not let itself be controlled.
    property int percent: 0

    // The last value asked for; 0 to only read the current one.
    property int wanted: 0

    function refresh(): void {
        if (script.running)
            return
        wanted = 0
        script.run()
    }

    function set(value: int): void {
        percent = wanted = value
        if (!script.running)
            script.run()
    }

    Process {
        id: script

        property int sent

        function run(): void {
            sent = root.wanted
            exec(["bash", Quickshell.shellPath("scripts/brightness"), root.output,
                ...(sent > 0 ? [sent] : [])])
        }

        stdout: StdioCollector {
            onStreamFinished: if (root.wanted === 0) root.percent = parseInt(text) || 0
        }
        // A monitor is slower than the pointer: skip to the latest value.
        onExited: if (sent !== root.wanted) run()
    }
}
