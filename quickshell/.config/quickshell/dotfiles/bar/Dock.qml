pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import ".."

PanelWindow {
    id: dock

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property var pinnedApps: {
        const apps = DesktopEntries.applications.values;
        return BarLayout.dockApps.map(id => apps.find(app => app.id === id.replace(/\.desktop$/, "")))
            .filter(app => app);
    }

    visible: BarLayout.dock && !(monitor?.activeWorkspace?.hasFullscreen ?? false)
    color: "transparent"
    anchors.bottom: true
    margins.bottom: 8
    implicitWidth: shortcuts.implicitWidth + 16
    implicitHeight: 40
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.namespace: "dotfiles-dock"

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.accent
        radius: 6

        Row {
            id: shortcuts
            anchors.centerIn: parent
            spacing: 5

            StatusButton {
                text: "󰣇"
                hint: "Aplicativos"
                implicitWidth: 32
                implicitHeight: 32
                onClicked: Desktop.utility(["menu", "apps"])
            }
            Repeater {
                model: dock.pinnedApps

                StatusButton {
                    id: shortcut
                    required property DesktopEntry modelData
                    implicitWidth: 32
                    implicitHeight: 32
                    hint: modelData.name
                    onClicked: Desktop.app([modelData.id + ".desktop"])

                    contentItem: Image {
                        source: Quickshell.iconPath(shortcut.modelData.icon || "application-x-executable")
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }
    }
}
