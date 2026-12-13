pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.common

// Installed applications and their open windows.
Singleton {
    id: root

    // Windows of every running application, by desktop entry id, oldest first.
    readonly property var windows: {
        // byId() and heuristicLookup() do not notify: reading the list is what
        // updates this when applications are installed or removed.
        const installed = DesktopEntries.applications.values
        const result = {}
        for (const window of Hyprland.toplevels.values) {
            const entry = window.wayland
                ? DesktopEntries.heuristicLookup(window.wayland.appId) : null
            if (entry && installed.includes(entry))
                result[entry.id] = (result[entry.id] ?? []).concat(window)
        }
        return result
    }

    readonly property list<DesktopEntry> pinned: {
        DesktopEntries.applications.values
        // An uninstalled application keeps its place until it comes back.
        return Settings.launchers.map(id => DesktopEntries.byId(id))
            .filter(entry => entry !== null)
    }
    readonly property list<DesktopEntry> running: Object.keys(windows)
        .filter(id => !Settings.launchers.includes(id))
        .map(id => DesktopEntries.byId(id))

    // Last window chosen from the dock and last launch, by desktop entry id.
    property var lastWindow: ({})
    property var lastLaunch: ({})

    function windowsOf(entry: DesktopEntry): var {
        return windows[entry.id] ?? []
    }

    function workspacesOf(entry: DesktopEntry): var {
        const numbers = windowsOf(entry).map(window => window.workspace?.id ?? 0)
        return [...new Set(numbers)].filter(number => number > 0).sort((a, b) => a - b)
    }

    // Goes through the windows of an application one click at a time, or starts
    // it. A slow start must not turn impatient clicks into several copies.
    function activate(entry: DesktopEntry): void {
        const open = windowsOf(entry)
        if (open.length > 0) {
            const last = open.findIndex(window => window.address === lastWindow[entry.id])
            const next = open[(last + 1) % open.length]
            lastWindow[entry.id] = next.address
            next.wayland.activate()
        } else if (Date.now() - (lastLaunch[entry.id] ?? 0) > 5000) {
            lastLaunch[entry.id] = Date.now()
            launch(entry)
        }
    }

    function launch(entry: DesktopEntry): void {
        Session.run(entry.runInTerminal ? ["foot", ...entry.command] : entry.command,
            entry.workingDirectory)
    }

    function openNewWindow(entry: DesktopEntry): void {
        const action = entry.actions.find(action =>
            /^new[-_ ]?window$/i.test(action.id) || /^new window$/i.test(action.name))
        if (action)
            Session.run(action.command, entry.workingDirectory)
        else
            launch(entry)
    }

    function closeAll(entry: DesktopEntry): void {
        for (const window of windowsOf(entry))
            window.wayland.close()
    }

    function pin(entry: DesktopEntry): void {
        Settings.launchers = [...Settings.launchers, entry.id]
    }

    function unpin(entry: DesktopEntry): void {
        Settings.launchers = Settings.launchers.filter(id => id !== entry.id)
    }

    // Moves a launcher in front of another one, or to the end.
    function moveBefore(id: string, target: string): void {
        if (id === target)
            return
        const others = Settings.launchers.filter(other => other !== id)
        others.splice(target ? others.indexOf(target) : others.length, 0, id)
        Settings.launchers = others
    }
}
