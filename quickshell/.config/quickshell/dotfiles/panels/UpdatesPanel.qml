import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."

ColumnLayout {
    id: updates
    property string result: ""

    StatusButton {
        text: check.running ? "Consultando…" : "Consultar atualizações"
        enabled: !check.running
        onClicked: check.running = true
    }
    PanelText {
        Layout.fillWidth: true
        text: updates.result
        wrapMode: Text.Wrap
    }

    Process {
        id: check
        command: ["sh", "-c", "command -v checkupdates >/dev/null || { echo 'Instale pacman-contrib para consultar.'; exit; }; checkupdates"]
        stdout: StdioCollector { onStreamFinished: updates.result = text.trim() || "Nenhuma atualização encontrada." }
        onExited: code => {
            if (code !== 0 && code !== 2)
                updates.result = "Não foi possível consultar as atualizações.";
        }
    }
}
