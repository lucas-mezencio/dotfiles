import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import ".."

RowLayout {
    id: control

    required property string output
    property int brightness: -1
    property int pending: -1
    property string error: ""

    visible: brightness >= 0

    function request(value: int): void {
        pending = Math.max(1, Math.min(100, value));
        debounce.restart();
    }

    function applyPending(): void {
        if (pending < 0 || worker.running)
            return;
        worker.command = [Desktop.home + "/.local/bin/dotfiles-desktop",
            "brightness", "set", output, String(pending)];
        pending = -1;
        worker.running = true;
    }

    Timer {
        id: debounce
        interval: 200
        onTriggered: control.applyPending()
    }

    StatusButton {
        text: "−"
        hint: "Abaixar brilho · " + control.output
        onClicked: control.request((control.pending < 0 ? Math.round(slider.value) : control.pending) - 5)
    }
    Slider {
        id: slider
        Layout.fillWidth: true
        from: 1
        to: 100
        stepSize: 1
        value: Math.max(1, control.brightness)
        Accessible.name: "Brilho de " + control.output
        onMoved: control.request(Math.round(value))
    }
    StatusButton {
        text: "+"
        hint: "Aumentar brilho · " + control.output
        onClicked: control.request((control.pending < 0 ? Math.round(slider.value) : control.pending) + 5)
    }
    PanelText {
        text: control.error ? "Falha" : Math.round(slider.value) + "%"
        color: control.error ? Theme.danger : Theme.text
    }

    Process {
        id: worker

        command: [Desktop.home + "/.local/bin/dotfiles-desktop", "brightness", "get", control.output]
        running: true
        stdout: StdioCollector { id: result }
        onExited: exitCode => {
            const reported = result.text.trim();
            if (exitCode === 0 && /^[0-9]+$/.test(reported)) {
                control.brightness = Number(reported);
                control.error = "";
            } else if (control.brightness >= 0) {
                control.error = "Não foi possível ajustar o brilho.";
            }
            if (!debounce.running)
                control.applyPending();
        }
    }
}
