import Quickshell.Networking
import qs.widgets

// Shows which link is up, not whether the Internet can be reached.
DockButton {
    id: root

    readonly property var links: Networking.devices.values.filter(device => device.connected)
    readonly property bool wired: links.some(device => device.type === DeviceType.Wired)
    readonly property var wifi: links.filter(device => device.type === DeviceType.Wifi)
        .map(device => device.networks.values.find(network => network.connected))
        .find(network => network !== undefined)

    icon: wired ? "ethernet-port" : !wifi ? "globe-off"
        : wifi.signalStrength <= 0.33 ? "wifi-low"
            : wifi.signalStrength <= 0.66 ? "wifi-high" : "wifi"
    onClicked: panel.toggle()

    NetworkPanel {
        id: panel

        dock: root.dock
        anchorItem: root
    }
}
