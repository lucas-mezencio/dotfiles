import QtQuick
import Quickshell
import ".."

Row {
    id: indicators
    required property ShellScreen barScreen
    spacing: BarLayout.spacing

    StatusButton {
        visible: Desktop.recording
        text: "󰑊"
        ink: Theme.danger
        hint: "Parar gravação"
        onClicked: Desktop.utility(["record"])
    }
    StatusButton {
        visible: Desktop.nightLight
        text: "󰔎"
        hint: "Desativar luz noturna"
        onClicked: Desktop.setNightLight()
    }
    StatusButton {
        visible: BarLayout.notifications && Notifications.dnd
        text: "󰂛"
        hint: "Desativar Não Perturbe"
        onClicked: Notifications.dnd = false
    }
    StatusButton {
        visible: Desktop.stayAwake
        text: "󰅶"
        hint: "Desativar Manter acordado"
        onClicked: Desktop.toggleStayAwake()
    }
    StatusButton {
        visible: Desktop.presentation
        text: "󰐨"
        hint: "Encerrar modo apresentação"
        onClicked: Desktop.togglePresentation()
    }
}
