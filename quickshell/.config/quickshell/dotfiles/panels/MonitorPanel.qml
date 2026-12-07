import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import ".."

ColumnLayout {
    Repeater {
        model: Hyprland.monitors

        ColumnLayout {
            id: displayRow
            required property HyprlandMonitor modelData
            Layout.fillWidth: true

            PanelText {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: displayRow.modelData.name + " · " + displayRow.modelData.description
            }
            PanelText {
                color: Theme.muted
                text: displayRow.modelData.width + "×" + displayRow.modelData.height + " @" +
                    Math.round(displayRow.modelData.lastIpcObject.refreshRate ?? 0) + " Hz · " + displayRow.modelData.scale + "×"
            }
            MonitorBrightness {
                Layout.fillWidth: true
                output: displayRow.modelData.name
            }
        }
    }
    StatusButton { text: Desktop.nightLight ? "Desativar luz noturna" : "Ativar luz noturna"; onClicked: Desktop.setNightLight() }
    MonitorArrangement { Layout.fillWidth: true }
}
