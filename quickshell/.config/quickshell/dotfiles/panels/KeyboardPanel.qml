import QtQuick.Layouts
import ".."

ColumnLayout {
    PanelText { text: Desktop.keyboard }
    StatusButton {
        text: "Próximo layout"
        enabled: Desktop.keyboardDevice.length > 0
        onClicked: Desktop.run(["hyprctl", "switchxkblayout", Desktop.keyboardDevice, "next"])
    }
}
