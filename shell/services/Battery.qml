pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

// The battery of a laptop, and a warning when it runs low.
Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool present: device?.isLaptopBattery ?? false
    readonly property int percent: Math.round((device?.percentage ?? 0) * 100)
    readonly property bool draining: present && UPower.onBattery
    readonly property bool low: draining && percent <= 20

    readonly property string icon: !draining ? "battery-charging"
        : low ? "battery-warning" : percent <= 40 ? "battery-low"
            : percent <= 75 ? "battery-medium" : "battery-full"

    readonly property string description: {
        const time = seconds => {
            const minutes = Math.round(seconds / 60)
            return minutes < 60 ? minutes + " min"
                : Math.floor(minutes / 60) + " h " + minutes % 60 + " min"
        }
        if (draining)
            return device.timeToEmpty > 0 ? time(device.timeToEmpty) + " left" : "On battery"
        if (device?.state === UPowerDeviceState.Charging)
            return device.timeToFull > 0
                ? "Charging, full in " + time(device.timeToFull) : "Charging"
        return percent >= 99 ? "Full" : "Plugged in, not charging"
    }

    // The last level that was announced since the charger was unplugged.
    property int announced: 100

    onPercentChanged: announce()
    onDrainingChanged: announce()

    function announce(): void {
        if (!draining) {
            announced = 100
            return
        }
        const level = percent <= 10 ? 10 : percent <= 20 ? 20 : 100
        if (level >= announced)
            return
        announced = level
        Quickshell.execDetached(["notify-send", "--app-name=Vanilla HyprArch",
            "--urgency=" + (level === 10 ? "critical" : "normal"),
            "--icon=" + (level === 10 ? "battery-caution" : "battery-low"),
            level === 10 ? "Battery almost empty" : "Battery low", percent + "% left"])
    }
}
