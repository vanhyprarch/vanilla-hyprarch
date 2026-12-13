import QtQuick
import qs.common
import qs.services

// Opens everything that can be opened, one after the other, and quits. See
// tests/panels, which adds it to a copy of the shell.
Timer {
    id: root

    required property list<var> overlays
    property var steps: null
    property var visited: []

    interval: 400
    repeat: true
    running: true

    // The objects below this one for which "wanted" is true.
    function find(object: var, wanted: var): var {
        const below = [object.contentItem].concat(Array.from(object.data ?? []))
            .filter(other => other)
        return [...new Set([].concat(wanted(object) ? [object] : [],
            ...below.map(other => find(other, wanted))))]
    }

    function plan(): void {
        const dock = Popups.docks[0]
        const windows = find(dock, object => object.anchorItem !== undefined).concat(overlays)
        // These two cannot be reached from outside: ask for them as the user does.
        const launchers = find(dock, object => object.openMenu)[0]
        const add = find(launchers, object => object.text === "+")[0].parent
        steps = [...windows.map(window => () => window.toggle()),
            () => launchers.openMenu(Apps.pinned[0], add),
            () => find(add, object => object.clicked)[0].clicked(null),
            () => Popups.close()]
    }

    function note(): void {
        if (!Popups.current)
            return
        const center = find(Popups.current, object => object.trail)[0]
        visited.push(center ? center.page.title : Popups.current.toString().split("_QMLTYPE")[0])
        // The command center has pages inside.
        if (center && center.trail.length === 1)
            steps = find(center, object => object.entries && object.title && !object.trail)
                .slice(1).map(page => () => center.open(page)).concat(steps)
    }

    onTriggered: {
        if (steps === null) {
            plan()
        } else if (steps.length > 0) {
            steps.shift()()
            note()
        } else {
            console.log("visited: " + visited.length + " (" + visited.join(", ") + ")")
            Qt.quit()
        }
    }
}
