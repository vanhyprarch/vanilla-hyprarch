import QtQuick
import Quickshell
import Quickshell.Io

// A configuration file written from the settings, for a program that cannot
// read them by itself.
Scope {
    id: root

    required property string name
    required property string contents
    // Shell command that makes the program notice.
    required property string reload
    readonly property string directory: (Quickshell.env("XDG_STATE_HOME")
        || Quickshell.env("HOME") + "/.local/state") + "/vanhyprarch"

    Component.onCompleted: write.restart()
    onContentsChanged: write.restart()

    // One choice in a panel can change more than one setting.
    Timer {
        id: write

        interval: 300
        onTriggered: {
            if (file.text() === root.contents)
                return
            file.setText(root.contents)
            Quickshell.execDetached(["sh", "-c", root.reload])
        }
    }

    FileView {
        id: file

        path: root.directory + "/" + root.name
        blockLoading: true
        blockWrites: true
        printErrors: false
    }
}
