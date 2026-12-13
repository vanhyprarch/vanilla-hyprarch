pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.common
import qs.widgets

// Switches Bluetooth and connects known devices. Pairing new ones, with its
// codes and confirmations, is left to bluetui.
DockPopup {
    Column {
        id: content

        readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
        readonly property bool on: adapter?.state === BluetoothAdapterState.Enabled
        readonly property bool changing: adapter?.state === BluetoothAdapterState.Enabling
            || adapter?.state === BluetoothAdapterState.Disabling

        spacing: Style.sectionGap

        // Through rfkill, because systemd remembers it for the next start. BlueZ
        // turns the adapter back on by itself once it is no longer blocked. Only
        // the adapter: on some laptops another switch removes it altogether.
        function toggle(): void {
            if (!on && adapter.state !== BluetoothAdapterState.Blocked)
                adapter.enabled = true
            else
                Quickshell.execDetached(["sh", "-c", `rfkill ${on ? "block" : "unblock"} `
                    + `$(rfkill -rno ID,DEVICE | sed -n 's/ ${adapter.adapterId}$//p')`])
        }

        Heading { text: "Bluetooth" }

        Separator {}

        ToggleRow {
            text: "Bluetooth"
            status: content.adapter?.state === BluetoothAdapterState.Enabling ? "Turning on…"
                : content.adapter?.state === BluetoothAdapterState.Disabling ? "Turning off…"
                    : content.on ? "On" : "Off"
            checked: content.on
            enabled: content.adapter !== null && !content.changing
            onToggled: content.toggle()
        }

        Separator { visible: content.on }

        Column {
            visible: content.on
            width: parent.width
            spacing: Style.rowGap

            SectionHeading { text: "PAIRED DEVICES" }

            Repeater {
                id: devices

                model: ScriptModel {
                    values: (content.on ? content.adapter.devices.values : [])
                        .filter(device => device.paired)
                        .sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name))
                }

                ActionRow {
                    id: row

                    required property BluetoothDevice modelData
                    // A forgotten device is null for the last moments of its row.
                    readonly property bool connected: modelData?.connected ?? false
                    readonly property var status: modelData?.state
                    readonly property bool changing: status === BluetoothDeviceState.Connecting
                        || status === BluetoothDeviceState.Disconnecting
                    property bool confirming: false

                    width: content.width
                    text: modelData?.name ?? ""
                    textSize: Style.bodySize
                    detail: (status === BluetoothDeviceState.Connecting ? "Connecting…"
                        : status === BluetoothDeviceState.Disconnecting ? "Disconnecting…"
                            : connected ? "Connected" : "Not connected")
                        + (modelData?.batteryAvailable
                            ? " · " + Math.round(modelData.battery * 100) + "%" : "")
                    selected: connected
                    informative: changing
                    onActivated: {
                        if (connected) {
                            modelData.disconnect()
                            return
                        }
                        // Lets it come back on its own from now on.
                        modelData.trusted = true
                        modelData.connect()
                    }

                    leading: AppIcon {
                        icon: row.modelData?.icon ?? ""
                        fallback: "bluetooth"
                        size: Style.iconSize
                    }
                    trailing: Row {
                        spacing: Style.contentGap

                        Note {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !row.changing
                            text: row.connected ? "Disconnect" : "Connect"
                        }

                        InlineButton {
                            text: row.confirming ? "Confirm" : "Forget"
                            onClicked: {
                                if (row.confirming)
                                    row.modelData.forget()
                                else
                                    row.confirming = true
                            }
                        }
                    }
                }
            }

            Note {
                visible: devices.count === 0
                text: "No paired devices"
            }
        }

        TextButton {
            visible: content.on
            width: parent.width
            text: "Pair a new device"
            onClicked: {
                Popups.close()
                Session.run(["foot", "--app-id=vanhyprarch-terminal", "bluetui"], "")
            }
        }
    }
}
