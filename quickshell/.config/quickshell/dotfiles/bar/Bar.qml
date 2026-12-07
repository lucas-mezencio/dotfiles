pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland
import ".."

PanelWindow {
    id: bar

    anchors { top: true; left: true; right: true }
    implicitHeight: BarLayout.height
    color: Theme.background
    WlrLayershell.namespace: "dotfiles-bar"

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property MprisPlayer player: Mpris.players.values.find(player => player.isPlaying)
        ?? Mpris.players.values[0] ?? null
    readonly property var widgets: ({
        menu: menuComponent, workspaces: workspacesComponent, activeWindow: activeWindowComponent,
        indicators: indicatorsComponent, media: mediaComponent, clock: clockComponent,
        reminders: BarLayout.reminders ? remindersComponent : null,
        worldClock: worldClockComponent, tray: trayComponent, agents: agentsComponent, keyboard: keyboardComponent,
        bluetooth: bluetoothComponent, network: networkComponent, microphone: microphoneComponent, audio: audioComponent,
        monitors: monitorsComponent, battery: batteryComponent,
        notifications: BarLayout.notifications ? notificationsComponent : null,
        power: powerComponent, weather: weatherComponent, updates: updatesComponent
    })

    WidgetRow {
        names: BarLayout.left
        components: bar.widgets
        anchors.left: parent.left
        anchors.leftMargin: 5
        anchors.verticalCenter: parent.verticalCenter
    }
    WidgetRow {
        names: BarLayout.centerBegin
        components: bar.widgets
        anchors.right: center.left
        anchors.rightMargin: BarLayout.spacing
        anchors.verticalCenter: parent.verticalCenter
    }
    WidgetRow {
        id: center
        names: BarLayout.center
        components: bar.widgets
        anchors.centerIn: parent
    }
    WidgetRow {
        names: BarLayout.centerEnd
        components: bar.widgets
        anchors.left: center.right
        anchors.leftMargin: BarLayout.spacing
        anchors.verticalCenter: parent.verticalCenter
    }
    WidgetRow {
        names: BarLayout.right
        components: bar.widgets
        anchors.right: parent.right
        anchors.rightMargin: 5
        anchors.verticalCenter: parent.verticalCenter
    }

    Component {
        id: menuComponent
        StatusButton {
            text: "󰣇"
            hint: "Menu"
            onClicked: Desktop.utility(["menu"])
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: Desktop.togglePanel("power", bar.screen)
            }
        }
    }
    Component { id: workspacesComponent; Workspaces { monitor: bar.monitor } }
    Component {
        id: activeWindowComponent
        PanelText {
            readonly property HyprlandToplevel window: bar.monitor?.activeWorkspace?.toplevels.values.find(w => w.activated)
                ?? bar.monitor?.activeWorkspace?.toplevels.values[0] ?? null
            visible: text.length > 0
            text: window?.title ?? ""
            height: BarLayout.height
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.pixelSize: 12
            color: Theme.muted
        }
    }
    Component { id: indicatorsComponent; Indicators { barScreen: bar.screen } }
    Component {
        id: remindersComponent
        StatusButton {
            text: "󰢌"
            hint: "Lembretes"
            onClicked: Desktop.togglePanel("reminders", bar.screen)
        }
    }
    Component {
        id: mediaComponent
        StatusButton {
            visible: bar.player !== null
            text: bar.player?.isPlaying ? "󰐊" : "󰏤"
            hint: bar.player?.trackTitle ?? "Mídia"
            onClicked: Desktop.togglePanel("media", bar.screen)
        }
    }
    Component {
        id: clockComponent
        StatusButton {
            property bool alternate: false
            text: Qt.formatDateTime(Desktop.date, alternate ? BarLayout.clockAlternateFormat : BarLayout.clockFormat)
            hint: "Calendário"
            onClicked: Desktop.togglePanel("calendar", bar.screen)
            TapHandler { acceptedButtons: Qt.RightButton; onTapped: parent.alternate = !parent.alternate }
        }
    }
    Component {
        id: worldClockComponent
        StatusButton {
            text: "󰖟"
            hint: "Relógio mundial"
            onClicked: Desktop.togglePanel("worldClock", bar.screen)
        }
    }
    Component { id: trayComponent; Tray {} }
    Component {
        id: agentsComponent
        StatusButton {
            readonly property var primary: AgentUsage.primary
            visible: primary !== null
            text: "󰚩" + ((primary?.windows.length ?? 0) > 0
                ? " " + Math.round(primary.windows[0].percent) + "%" : "")
            hint: AgentUsage.readers.length > 1 ? "Consumo dos agentes" : (primary?.name ?? "Agentes")
            onClicked: Desktop.togglePanel("agents", bar.screen)
        }
    }
    Component {
        id: keyboardComponent
        StatusButton {
            text: Desktop.keyboard.startsWith("Portuguese") ? "BR" : Desktop.keyboard.split(/\s/)[0].slice(0, 4)
            hint: Desktop.keyboard
            onClicked: Desktop.togglePanel("keyboard", bar.screen)
        }
    }
    Component {
        id: bluetoothComponent
        StatusButton {
            visible: Bluetooth.defaultAdapter !== null
            text: Bluetooth.defaultAdapter?.enabled ? "󰂯" : "󰂲"
            hint: "Bluetooth"
            onClicked: Desktop.togglePanel("bluetooth", bar.screen)
        }
    }
    Component {
        id: networkComponent
        StatusButton {
            readonly property var connection: Networking.devices.values.find(device => device.connected)
            text: !connection ? "󰖪" : connection.type === DeviceType.Wifi ? "󰖩" : "󰈀"
            hint: "Rede"
            onClicked: Desktop.togglePanel("network", bar.screen)
        }
    }
    Component {
        id: microphoneComponent
        StatusButton {
            id: microphone
            readonly property PwNode sourceNode: Pipewire.defaultAudioSource
            visible: sourceNode?.audio != null
            text: sourceNode?.audio?.muted ? "󰍭" : "󰍬"
            hint: sourceNode?.audio?.muted ? "Microfone mudo" : "Microfone"
            PwObjectTracker { objects: microphone.sourceNode ? [microphone.sourceNode] : [] }

            onClicked: {
                if (sourceNode?.audio)
                    sourceNode.audio.muted = !sourceNode.audio.muted;
            }
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: Desktop.togglePanel("audio", bar.screen)
            }
        }
    }
    Component {
        id: audioComponent
        AudioWidget { barScreen: bar.screen }
    }
    Component {
        id: monitorsComponent
        StatusButton {
            text: "󰍹"
            hint: "Monitores"
            onClicked: Desktop.togglePanel("monitors", bar.screen)
        }
    }
    Component {
        id: batteryComponent
        StatusButton {
            readonly property UPowerDevice battery: UPower.displayDevice
            visible: battery?.isLaptopBattery ?? false
            text: Math.round(100 * (battery?.percentage ?? 0)) + "%"
            hint: "Bateria"
            onClicked: Desktop.togglePanel("power", bar.screen)
        }
    }
    Component {
        id: notificationsComponent
        StatusButton {
            visible: BarLayout.notifications
            text: Notifications.dnd ? "󰂛" : "󰂚"
            highlighted: Notifications.unread > 0
            hint: "Histórico de notificações"
            onClicked: Desktop.togglePanel("notifications", bar.screen)
            TapHandler { acceptedButtons: Qt.RightButton; onTapped: Notifications.dnd = !Notifications.dnd }
        }
    }
    Component {
        id: powerComponent
        StatusButton {
            text: "󰐥"
            hint: "Sistema e energia"
            onClicked: Desktop.togglePanel("power", bar.screen)
        }
    }
    Component {
        id: weatherComponent
        StatusButton {
            visible: BarLayout.weatherLocation !== null
            text: "󰖕"
            hint: "Clima"
            onClicked: Desktop.togglePanel("weather", bar.screen)
        }
    }
    Component {
        id: updatesComponent
        StatusButton {
            text: "󰚰"
            hint: "Atualizações do Arch"
            onClicked: Desktop.togglePanel("updates", bar.screen)
        }
    }
}
