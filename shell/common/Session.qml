pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Starts programs the way key bindings do, as children of Hyprland: they get
// the whole session environment and survive a restart of the shell.
Singleton {
    function run(command: list<string>, directory: string): void {
        const quote = argument => "'" + argument.replace(/'/g, "'\\''") + "'"
        let line = command.map(quote).join(" ")
        if (directory)
            line = "cd " + quote(directory) + " && exec " + line
        Hyprland.dispatch("hl.dsp.exec_cmd([==[" + line + "]==])")
    }
}
