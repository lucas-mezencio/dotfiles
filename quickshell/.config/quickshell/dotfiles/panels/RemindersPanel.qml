pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."

ColumnLayout {
    id: reminders
    property string result: ""
    property var pending: []

    TextField {
        id: message
        Layout.fillWidth: true
        placeholderText: "Mensagem"
        maximumLength: 180
    }
    RowLayout {
        PanelText { text: "Em minutos" }
        SpinBox { id: minutes; from: 1; to: 720; value: 15; editable: true }
        StatusButton {
            text: "Agendar"
            enabled: !schedule.running
            onClicked: {
                schedule.command = ["systemd-run", "--user", "--quiet", "--collect",
                    "--unit=dotfiles-reminder-" + Quickshell.processId + "-" + Date.now(),
                    "--on-active=" + minutes.value + "min", "--timer-property=AccuracySec=1s",
                    "/usr/bin/notify-send", "--app-name=Lembretes", "--", "Lembrete",
                    message.text.trim() || ("Timer de " + minutes.value + " min")];
                schedule.running = true;
            }
        }
    }
    PanelText { text: reminders.result; visible: text.length > 0 }
    PanelText { text: "Lembretes ativos"; visible: reminders.pending.length > 0 }

    Repeater {
        model: reminders.pending
        RowLayout {
            required property var modelData
            PanelText {
                Layout.fillWidth: true
                text: Qt.formatDateTime(new Date(modelData.next / 1000), "dd/MM HH:mm")
            }
            StatusButton {
                text: "Cancelar"
                enabled: !cancel.running
                onClicked: {
                    cancel.command = ["systemctl", "--user", "stop", modelData.unit];
                    cancel.running = true;
                }
            }
        }
    }

    Process {
        id: schedule
        onExited: code => {
            reminders.result = code === 0 ? "Lembrete agendado." : "Não foi possível agendar.";
            listing.running = true;
        }
    }

    Process {
        id: cancel
        onExited: code => {
            reminders.result = code === 0 ? "Lembrete cancelado." : "Não foi possível cancelar.";
            listing.running = true;
        }
    }

    Process {
        id: listing
        command: ["systemctl", "--user", "list-timers", "--output=json", "dotfiles-reminder-*.timer"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const now = Date.now() * 1000;
                    reminders.pending = JSON.parse(text).filter(item => item.next > now);
                } catch (error) {
                    reminders.pending = [];
                }
            }
        }
    }

    Timer {
        running: true
        repeat: true
        triggeredOnStart: true
        interval: 10000
        onTriggered: listing.running = true
    }
}
