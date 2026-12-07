import QtQuick
import Quickshell.Hyprland
import ".."

Row {
    id: workspaces

    required property HyprlandMonitor monitor
    readonly property var visibleWorkspaces: Hyprland.workspaces.values.filter(
        workspace => workspace.monitor === monitor && !workspace.name.startsWith("special:"))
    spacing: 2

    Repeater {
        model: workspaces.visibleWorkspaces

        StatusButton {
            required property HyprlandWorkspace modelData
            text: modelData.name === String(modelData.id) && modelData.id > 0
                ? String((modelData.id - 1) % 10 + 1) : modelData.name
            hint: "Workspace " + modelData.name
            highlighted: modelData.active
            ink: modelData.urgent ? Theme.danger : highlighted ? Theme.accent : Theme.text
            onClicked: modelData.activate()
        }
    }
}
