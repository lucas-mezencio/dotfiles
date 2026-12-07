import QtQuick
import Quickshell
import Quickshell.Services.Greetd
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property string preferredOutput: Quickshell.env("DOTFILES_GREETER_OUTPUT") || ""
    readonly property ShellScreen promptScreen: Quickshell.screens.find(
        screen => screen.name === preferredOutput) ?? Quickshell.screens[0] ?? null

    GreeterAuth {
        id: authentication
        backend: Greetd
        account: Quickshell.env("DOTFILES_GREETER_USER") || ""
        session: ["/usr/local/share/dotfiles-greeter/session",
            Quickshell.env("DOTFILES_GREETER_PROFILE") || "generic"]
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property ShellScreen modelData
            readonly property bool interactive: modelData === root.promptScreen
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: interactive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.namespace: "dotfiles-greeter"
            color: "#1a1b26"

            GreeterView {
                anchors.fill: parent
                auth: authentication
                interactive: window.interactive
            }
        }
    }
}
