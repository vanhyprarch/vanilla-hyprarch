pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Starts programs the way key bindings do, as children of Hyprland: they get
// the whole session environment and survive a restart of the shell.
Singleton {
    // "command" is untyped on purpose: an array taken out of a JavaScript object
    // reaches a list<string> parameter empty.
    function run(command: var, directory = ""): void {
        const quote = argument => "'" + argument.replace(/'/g, "'\\''") + "'"
        let line = Array.from(command, quote).join(" ")
        if (directory)
            line = "cd " + quote(directory) + " && exec " + line
        Hyprland.dispatch("hl.dsp.exec_cmd([==[" + line + "]==])")
    }

    // Text programs that belong to the desktop. Always in foot, the terminal they
    // were tried with. For the window see hypr/core.lua.
    function runText(command: var): void {
        run(["foot", "--app-id=vanhyprarch-terminal", ...command])
    }
}
