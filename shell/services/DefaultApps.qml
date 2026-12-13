pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Which application opens web pages, text files and terminals, see
// scripts/default-apps.
Singleton {
    id: root

    // For each category, "current" and "choices": desktop entry ids.
    property var categories: ({})

    function refresh(): void {
        run([])
    }

    function choose(category: string, id: string): void {
        run([category, id])
    }

    function run(change: var): void {
        script.exec(["python", Quickshell.shellPath("scripts/default-apps"), ...change])
    }

    Process {
        id: script

        stdout: StdioCollector {
            onStreamFinished: if (text) root.categories = JSON.parse(text)
        }
    }
}
