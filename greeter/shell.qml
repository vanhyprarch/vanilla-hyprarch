import QtQuick
import QtQuick.VectorImage
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd

// The login screen. greetd checks the password through PAM and starts the
// desktop. The lock screen looks the same, see xdg/hypr/hyprlock.conf: what
// changes here has to change there.
ShellRoot {
    id: root

    property string user
    // Typed, and not yet asked for by greetd.
    property string password
    property string message
    readonly property bool busy: Greetd.state !== GreetdState.Inactive

    function submit(text: string): void {
        if (busy || user === "")
            return
        password = text
        message = ""
        Greetd.createSession(user)
    }

    // The first account that belongs to a person.
    Process {
        command: ["getent", "passwd"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.user = text.split("\n").map(line => line.split(":"))
                .filter(account => account[2] >= 1000 && account[2] < 60000)
                .sort((a, b) => a[2] - b[2])[0]?.[0] ?? ""
        }
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse): void {
            if (responseRequired) {
                Greetd.respond(root.password)
                root.password = ""
            } else {
                // For example that the account is locked after too many attempts,
                // and, as a second message, for how long.
                root.message += (root.message ? "\n" : "") + message
            }
        }

        function onAuthFailure(): void {
            root.message = root.message || "Authentication failed"
        }

        // Comes after every wrong password too: Quickshell closes a session that
        // greetd has already closed.
        function onError(error): void {
            console.warn(error)
            root.message = root.message || "Login is not possible"
        }

        function onReadyToLaunch(): void {
            // Hyprland says it too, but too late for logind, which decides at
            // login which session is the user's main one. An older SSH login would
            // win, and the desktop would need a password even to suspend.
            Greetd.launch(["systemd-cat", "--identifier=hyprland", "start-hyprland"],
                ["XDG_SESSION_TYPE=wayland"], true)
        }
    }

    // Hyprland makes it as large as the screen.
    FloatingWindow {
        id: window

        readonly property real unit: Math.min(width, height) / 1080

        function px(size: real): int {
            return Math.max(1, Math.round(size * unit))
        }

        color: "#000000"

        FocusScope {
            anchors.fill: parent
            focus: true

            // After a visit to another terminal Qt ignores the keyboard, as it
            // believes that nothing has changed (Qt 6.12). Start afresh, see
            // greeter/run.
            property bool used: false

            Window.onActiveChanged: {
                if (Window.active)
                    used = true
                else if (used)
                    Qt.exit(75)
            }

            Keys.onPressed: event => {
                if (event.key === Qt.Key_F1)
                    shutdown.run()
                else if (event.key === Qt.Key_F2)
                    reboot.run()
            }

            component PowerLabel: Text {
                required property string command

                function run(): void {
                    Quickshell.execDetached(["systemctl", command])
                }

                color: "#D8D8D8"
                font.pixelSize: window.px(14)

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.run()
                }
            }

            Row {
                x: window.px(28)
                y: window.px(24)
                spacing: window.px(24)

                PowerLabel { id: shutdown; text: "F1 Shutdown"; command: "poweroff" }
                PowerLabel { id: reboot; text: "F2 Reboot"; command: "reboot" }
            }

            VectorImage {
                id: logo

                anchors.horizontalCenter: parent.horizontalCenter
                y: (parent.height - window.px(165)) / 2 - window.px(24)
                width: window.px(108)
                height: window.px(108)
                source: "file://" + Quickshell.shellDir + "/../shell/assets/logo.svg"
                fillMode: VectorImage.PreserveAspectFit
                preferredRendererType: VectorImage.CurveRenderer
            }

            Rectangle {
                id: field

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: logo.bottom
                anchors.topMargin: window.px(29)
                width: window.px(252)
                height: window.px(28)
                color: "#000000"
                border.width: window.px(1)
                border.color: root.busy ? "#595959" : root.message ? "#BE5015" : "#FCDA02"

                TextInput {
                    id: input

                    anchors.fill: parent
                    anchors.leftMargin: window.px(7)
                    anchors.rightMargin: window.px(7)
                    focus: true
                    readOnly: root.busy
                    clip: true
                    color: "#F2F2F2"
                    selectionColor: "#6D3523"
                    font.pixelSize: window.px(10)
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    onTextEdited: root.message = ""
                    onAccepted: {
                        root.submit(text)
                        text = ""
                    }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: field.bottom
                anchors.topMargin: window.px(10)
                text: root.message
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                color: "#BE5015"
                font.pixelSize: window.px(13)
            }
        }
    }
}
