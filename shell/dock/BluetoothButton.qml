import Quickshell.Bluetooth
import qs.widgets

DockButton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter

    visible: adapter !== null
    icon: adapter?.state !== BluetoothAdapterState.Enabled ? "bluetooth-off"
        : adapter.discovering ? "bluetooth-searching"
            : adapter.devices.values.some(device => device.connected)
                ? "bluetooth-connected" : "bluetooth"
    onClicked: panel.toggle()

    BluetoothPanel {
        id: panel

        dock: root.dock
        anchorItem: root
    }
}
