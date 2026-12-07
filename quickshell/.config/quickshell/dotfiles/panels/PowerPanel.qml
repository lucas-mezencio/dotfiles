import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import ".."

ColumnLayout {
    id: power

    property string pendingLabel: ""
    property var pendingCommand: []

    function confirm(label: string, command: var): void {
        pendingLabel = label;
        pendingCommand = command;
    }

    PanelText {
        text: "Perfil de energia"
    }
    RowLayout {
        StatusButton { text: "Economia"; highlighted: PowerProfiles.profile === PowerProfile.PowerSaver; onClicked: PowerProfiles.profile = PowerProfile.PowerSaver }
        StatusButton { text: "Equilibrado"; highlighted: PowerProfiles.profile === PowerProfile.Balanced; onClicked: PowerProfiles.profile = PowerProfile.Balanced }
        StatusButton {
            text: "Desempenho"
            visible: PowerProfiles.hasPerformanceProfile
            highlighted: PowerProfiles.profile === PowerProfile.Performance
            onClicked: PowerProfiles.profile = PowerProfile.Performance
        }
    }
    RowLayout {
        StatusButton {
            text: "Bloquear"
            onClicked: {
                Desktop.panel = "";
                Desktop.utility(["lock"]);
            }
        }
        StatusButton { text: "Suspender"; onClicked: power.confirm(text, ["systemctl", "suspend"]) }
        StatusButton { text: "Sair"; onClicked: power.confirm(text, ["uwsm", "stop"]) }
    }
    RowLayout {
        StatusButton { text: "Reiniciar"; onClicked: power.confirm(text, ["systemctl", "reboot"]) }
        StatusButton { text: "Desligar"; onClicked: power.confirm(text, ["systemctl", "poweroff"]) }
    }
    RowLayout {
        visible: power.pendingLabel.length > 0
        PanelText { text: power.pendingLabel + "?" }
        StatusButton {
            text: "Confirmar"
            ink: Theme.danger
            onClicked: {
                Desktop.run(power.pendingCommand);
                Desktop.panel = "";
            }
        }
        StatusButton { text: "Cancelar"; onClicked: power.pendingLabel = "" }
    }
}
