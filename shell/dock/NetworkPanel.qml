pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Networking
import qs.common
import qs.widgets

// Wired and wireless connections. Hidden and new enterprise networks are beyond
// what Quickshell offers; nmtui, part of NetworkManager, covers them.
DockPopup {
    Column {
        id: content

        readonly property var wiredDevices: Networking.devices.values
            .filter(device => device.type === DeviceType.Wired)
        readonly property var wifiDevices: Networking.devices.values
            .filter(device => device.type === DeviceType.Wifi && device.nmManaged)
        readonly property WifiDevice wifi: wifiDevices.find(device => device.connected)
            ?? wifiDevices[0] ?? null
        readonly property bool wifiOn: wifi !== null && Networking.wifiHardwareEnabled
            && Networking.wifiEnabled
        readonly property WifiNetwork connected:
            wifi?.networks.values.find(network => network.connected) ?? null

        // The last network the user chose, and why it could not be reached.
        property WifiNetwork chosen: null
        property string failure: ""
        property bool askPassword: false

        spacing: Style.sectionGap

        // Look for networks only while someone is watching.
        Component.onCompleted: scan(true)
        Component.onDestruction: scan(false)

        function scan(on: bool): void {
            for (const device of wifiDevices)
                device.scannerEnabled = on
        }

        // The rows of a network that disappears see it become null.
        function percent(network: WifiNetwork): string {
            return Math.round((network?.signalStrength ?? 0) * 100) + "%"
        }

        // From 0 to 2, like the icon of the dock. Coarse on purpose: the list is
        // sorted by it and should not move all the time.
        function level(network: WifiNetwork): int {
            const strength = network?.signalStrength ?? 0
            return strength <= 0.33 ? 0 : strength <= 0.66 ? 1 : 2
        }

        function isOpen(network: WifiNetwork): bool {
            return network?.security === WifiSecurityType.Open
                || network?.security === WifiSecurityType.Owe
        }

        function takesPassword(network: WifiNetwork): bool {
            return network?.security === WifiSecurityType.Sae
                || network?.security === WifiSecurityType.Wpa2Psk
                || network?.security === WifiSecurityType.WpaPsk
        }

        function choose(network: WifiNetwork): void {
            // The password it knows has just been refused.
            const refused = chosen === network && askPassword
            chosen = network
            failure = ""
            askPassword = refused || !network.known && takesPassword(network)
            if (!askPassword)
                network.connect()
        }

        Connections {
            target: content.chosen

            function onConnectionFailed(reason: int): void {
                const refused = reason === ConnectionFailReason.NoSecrets
                    || reason === ConnectionFailReason.WifiAuthTimeout
                content.askPassword = refused && content.takesPassword(content.chosen)
                content.failure = refused ? "Wrong password"
                    : reason === ConnectionFailReason.WifiNetworkLost
                        ? "Network lost" : "Connection failed"
            }
        }

        Heading { text: "Network" }

        Separator {}

        ValueRow {
            text: "Status"
            value: ({
                [NetworkConnectivity.Full]: "Connected",
                [NetworkConnectivity.Limited]: "Limited",
                [NetworkConnectivity.Portal]: "Captive portal",
                [NetworkConnectivity.None]: "Offline"
            })[Networking.connectivity] ?? "Unknown"
        }

        Separator { visible: wired.visible }

        Column {
            id: wired

            visible: content.wiredDevices.length > 0
            width: parent.width
            spacing: Style.rowGap

            SectionHeading { text: "WIRED" }

            Repeater {
                model: content.wiredDevices

                ActionRow {
                    id: wiredRow

                    required property WiredDevice modelData

                    width: content.width
                    color: Theme.normal
                    informative: true
                    text: "Ethernet"
                    textSize: Style.bodySize
                    detail: modelData?.name ?? ""
                    trailing: Label {
                        text: wiredRow.modelData?.connected ? wiredRow.modelData.linkSpeed + " Mb/s"
                            : wiredRow.modelData?.hasLink ? "Link available" : "Disconnected"
                    }
                }
            }
        }

        Separator {}

        Column {
            width: parent.width
            spacing: Style.rowGap

            ToggleRow {
                text: "Wi-Fi"
                status: !enabled ? "Unavailable" : checked ? "On" : "Off"
                checked: content.wifiOn
                enabled: content.wifi !== null && Networking.wifiHardwareEnabled
                onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            }

            ActionRow {
                visible: content.wifiOn
                width: parent.width
                color: Theme.normal
                informative: true
                text: content.connected?.name ?? "Not connected"
                textSize: Style.bodySize
                detail: content.wifi?.name ?? ""
                trailing: Label {
                    text: content.connected ? content.percent(content.connected) : ""
                }
            }
        }

        Separator { visible: content.wifiOn }

        Column {
            visible: content.wifiOn
            width: parent.width
            spacing: Style.rowGap

            SectionHeading { text: "AVAILABLE NETWORKS" }

            ListView {
                id: list

                width: parent.width
                height: Math.min(6, count) * (Style.compactRowHeight + spacing) - spacing
                spacing: Style.rowGap
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                // Keeps the rows, and with them the place in the list, when a
                // scan brings news.
                model: ScriptModel {
                    values: {
                        const rank = network => network.connected * 100
                            + (network.signalStrength > 0) * 50
                            + network.known * 10 + content.level(network)
                        return [...content.wifi?.networks.values ?? []].sort((a, b) =>
                            rank(b) - rank(a) || a.name.localeCompare(b.name))
                    }
                }

                ScrollMarker {
                    view: list
                }

                delegate: ActionRow {
                    id: row

                    required property WifiNetwork modelData
                    readonly property bool connected: modelData?.connected ?? false
                    readonly property bool known: modelData?.known ?? false
                    readonly property bool reachable: (modelData?.signalStrength ?? 0) > 0
                    readonly property bool failed: content.failure !== ""
                        && content.chosen === modelData

                    width: list.width - Style.px(8)
                    height: Style.compactRowHeight
                    text: modelData?.name ?? ""
                    textSize: Style.bodySize
                    weight: connected ? Font.Medium : Font.Normal
                    selected: connected
                    informative: connected || !reachable || !(known
                        || content.isOpen(modelData) || content.takesPassword(modelData))
                    onActivated: content.choose(modelData)

                    leading: Icon {
                        icon: ["wifi-low", "wifi-high", "wifi"][content.level(row.modelData)]
                        size: Style.px(18)
                    }
                    trailing: Row {
                        spacing: Style.contentGap

                        Note {
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: Style.captionSize
                            color: row.failed ? Theme.danger : Theme.muted
                            text: row.modelData?.stateChanging ? "Connecting…"
                                : row.failed ? content.failure
                                    : row.connected ? "Connected"
                                        : !row.reachable ? "Out of range"
                                            : content.percent(row.modelData) + " · "
                                                + (content.isOpen(row.modelData) ? "Open"
                                                    : content.takesPassword(row.modelData)
                                                        ? "Secured" : "Enterprise")
                        }

                        InlineButton {
                            visible: row.known
                            text: "Forget"
                            onClicked: row.modelData.forget()
                        }
                    }
                }
            }

            Note {
                visible: list.count === 0
                text: "No networks found"
            }
        }

        Rectangle {
            id: prompt

            // WPA2 wants at least eight characters and never answers to less.
            readonly property bool complete: password.text.length >= 8
                || password.text !== "" && content.chosen?.security === WifiSecurityType.Sae

            function submit(): void {
                if (!complete)
                    return
                content.failure = ""
                content.chosen.connectWithPsk(password.text)
                // Last, because it empties the field.
                content.askPassword = false
            }

            visible: content.askPassword && content.chosen !== null && content.wifiOn
            width: parent.width
            height: form.height + Style.rowPadding * 2
            color: Theme.normal
            onVisibleChanged: {
                password.text = ""
                if (visible)
                    password.forceActiveFocus()
            }

            Column {
                id: form

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Style.rowPadding
                spacing: Style.contentGap

                Label {
                    width: parent.width
                    text: "Password for " + (content.chosen?.name ?? "")
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                }

                Note {
                    visible: text !== ""
                    text: content.failure
                    color: Theme.danger
                }

                TextField {
                    id: password

                    echoMode: TextInput.Password
                    placeholder: "Password"
                    onAccepted: prompt.submit()
                    onCancelled: content.askPassword = false
                }

                Row {
                    spacing: Style.contentGap

                    TextButton {
                        width: (form.width - parent.spacing) / 2
                        text: "Cancel"
                        onClicked: content.askPassword = false
                    }

                    TextButton {
                        width: (form.width - parent.spacing) / 2
                        text: "Connect"
                        enabled: prompt.complete
                        onClicked: prompt.submit()
                    }
                }
            }
        }
    }
}
