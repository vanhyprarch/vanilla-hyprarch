import QtQuick
import qs.common
import qs.services
import qs.widgets

// Only on computers with a battery.
DockButton {
    id: root

    visible: Battery.present
    icon: Battery.icon
    color: Battery.low ? Theme.danger : Theme.text
    onClicked: popup.toggle()

    DockPopup {
        id: popup

        dock: root.dock
        anchorItem: root
        panelWidth: Style.menuWidth

        Column {
            spacing: Style.contentGap

            Heading { text: "Battery" }

            Text {
                text: Battery.percent + "%"
                color: Battery.low ? Theme.danger : Theme.text
                font.pixelSize: Style.headlineSize
            }

            Note { text: Battery.description }
        }
    }
}
