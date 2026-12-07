import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: toasts
    screen: Desktop.focusedScreen
    visible: Notifications.groups.length > 0
    anchors { top: true; right: true }
    margins { top: 6; right: 8 }
    implicitWidth: Math.min(386, (screen?.width ?? 410) - 16)
    implicitHeight: cards.implicitHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "dotfiles-notifications"
    mask: Region { item: cards }

    Column {
        id: cards
        width: toasts.width
        spacing: 6

        Repeater {
            model: Notifications.groups
            NotificationCard {
                required property var modelData
                width: cards.width
                entry: modelData.entry
                groupCount: modelData.count
            }
        }
    }
}
