import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import ".."

PanelWindow {
    id: panel

    readonly property var pages: ({
        power: { title: "Sistema", file: "PowerPanel.qml" },
        audio: { title: "Áudio", file: "AudioPanel.qml" },
        agents: { title: "Agentes", file: "AgentsPanel.qml" },
        bluetooth: { title: "Bluetooth", file: "BluetoothPanel.qml" },
        network: { title: "Rede", file: "NetworkPanel.qml" },
        monitors: { title: "Monitores", file: "MonitorPanel.qml" },
        media: { title: "Mídia", file: "MediaPanel.qml" },
        calendar: { title: "Calendário", file: "CalendarPanel.qml" },
        worldClock: { title: "Relógio mundial", file: "WorldClockPanel.qml" },
        keyboard: { title: "Teclado", file: "KeyboardPanel.qml" },
        notifications: { title: "Notificações", file: "../notifications/History.qml" },
        weather: { title: "Clima", file: "WeatherPanel.qml" },
        updates: { title: "Atualizações", file: "UpdatesPanel.qml" }
    })
    readonly property var page: Desktop.panel === "reminders" && BarLayout.reminders
        ? { title: "Lembretes", file: "RemindersPanel.qml" } : pages[Desktop.panel]
    screen: Desktop.panelScreen ?? Desktop.focusedScreen
    visible: !!page && (Desktop.panel !== "notifications" || BarLayout.notifications)
    anchors { top: true; right: true }
    margins { top: 6; right: 8 }
    implicitWidth: Math.min(408, (screen?.width ?? 440) - 16)
    implicitHeight: Math.min(header.height + contents.implicitHeight + 22, (screen?.height ?? 800) - BarLayout.height - 30)
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "dotfiles-panel"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    HyprlandFocusGrab {
        active: panel.visible && !!Hyprland.focusedMonitor
        windows: [panel]
        onCleared: Desktop.panel = ""
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.accent
        radius: 6
        focus: true
        Keys.onEscapePressed: Desktop.panel = ""

        Item {
            id: header
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
            height: 28

            PanelText {
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                text: panel.page?.title ?? ""
                font.bold: true
            }
            StatusButton {
                anchors.right: parent.right
                text: "×"
                hint: "Fechar painel"
                onClicked: Desktop.panel = ""
            }
        }

        ScrollView {
            id: scroll
            anchors { top: header.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; margins: 10 }
            contentHeight: contents.implicitHeight
            contentWidth: availableWidth
            clip: true

            Loader {
                id: contents
                width: scroll.availableWidth
                active: panel.visible
                source: panel.page ? Qt.resolvedUrl(panel.page.file) : ""
            }
        }
    }
}
