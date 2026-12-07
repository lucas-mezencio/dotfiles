import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: surface

    screen: Desktop.focusedScreen
    visible: (Desktop.stayAwake || Desktop.presentation) && !!screen
    anchors { top: true; left: true }
    implicitWidth: 1
    implicitHeight: 1
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    color: "transparent"
    WlrLayershell.namespace: "dotfiles-idle-inhibitor"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    IdleInhibitor {
        window: surface
        enabled: surface.visible
    }
}
