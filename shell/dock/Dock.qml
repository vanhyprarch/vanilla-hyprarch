import QtQuick
import QtQuick.VectorImage
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services
import qs.widgets

PanelWindow {
    id: root

    required property var modelData

    signal logoClicked()
    signal infoClicked()

    // The dock is drawn 56 units wide, which are 11 mm on a 27" monitor. A
    // smaller screen gets a thinner dock, though less than in proportion: equal
    // millimetres looked huge on a laptop, equal proportions were unreadable.
    // Measuring in millimetres makes the result independent of the resolution.
    readonly property real naturalUnit: {
        const width = screen.width / screen.physicalPixelDensity
        const plausible = width > 100 && width < 3000
        return plausible ? 11 * Math.sqrt(width / 600)
            * screen.physicalPixelDensity / 56 : 1
    }
    // What the user made of it, within reason if it was written by hand.
    readonly property real unit: naturalUnit
        * Math.max(smallest, Math.min(largest, Settings.dockScale))
    readonly property real smallest: 0.7
    readonly property real largest: 1.6

    function px(size: real): int {
        return Math.max(1, Math.round(size * unit))
    }

    screen: modelData
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    implicitWidth: px(56)
    color: Theme.background

    Component.onCompleted: Popups.docks = [...Popups.docks, root]
    Component.onDestruction: Popups.docks = Popups.docks.filter(dock => dock !== root)

    IdleInhibitor {
        window: root
        enabled: Idle.caffeine
    }

    MouseArea {
        anchors.fill: parent
        onPressed: Popups.close()
    }

    VectorImage {
        id: logo

        anchors.top: parent.top
        anchors.topMargin: root.px(12)
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.px(40)
        height: root.px(40)
        source: Qt.resolvedUrl("../assets/logo.svg")
        fillMode: VectorImage.PreserveAspectFit
        preferredRendererType: VectorImage.CurveRenderer

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.logoClicked()
        }
    }

    Workspaces {
        id: workspaces

        dock: root
        anchors.top: logo.bottom
        anchors.topMargin: root.px(13)
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Launchers {
        dock: root
        anchors.top: workspaces.bottom
        anchors.bottom: system.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: root.px(4)
        anchors.bottomMargin: root.px(4)
    }

    Column {
        id: system

        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.px(12)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: root.px(8)

        Tray {
            dock: root
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter

            BluetoothButton { dock: root }
            NetworkButton { dock: root }
            AudioButton { dock: root }
            DisplayButton { dock: root }
            PowerButton { dock: root }
            BatteryButton { dock: root }
            DockButton {
                dock: root
                icon: Settings.darkMode ? "moon" : "sun"
                onClicked: Settings.darkMode = !Settings.darkMode
            }
            DockButton {
                dock: root
                icon: "info"
                onClicked: root.infoClicked()
            }
        }

        Clock {
            dock: root
            anchors.horizontalCenter: parent.horizontalCenter
        }

        PowerMenu {
            dock: root
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
