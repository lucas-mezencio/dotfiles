import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Hyprland
import ".."

ColumnLayout {
    id: editor

    required property HyprlandMonitor monitor
    required property bool editable
    signal preview(string mode, string scale, int transform)
    readonly property var details: monitor?.lastIpcObject ?? ({})
    property real desiredScale: 1
    readonly property string currentMode: monitor
        ? monitor.width + "x" + monitor.height + "@" + Number(details.refreshRate).toFixed(3) : ""
    readonly property var modes: {
        const advertised = (details.availableModes ?? []).map(mode => mode.replace(/Hz$/, ""));
        const sameResolution = monitor ? monitor.width + "x" + monitor.height + "@" : "";
        const actual = advertised.find(mode => mode.startsWith(sameResolution)
            && Math.abs(Number(mode.split("@")[1]) - Number(details.refreshRate)) < 0.2);
        return actual ? advertised : (currentMode ? [currentMode].concat(advertised) : advertised);
    }
    readonly property var scales: {
        const options = [0.75, 1, 1.25, 1.5, 1.6, 1.75, 2, 2.5, 3, 4];
        if (monitor && !options.includes(monitor.scale))
            options.push(monitor.scale);
        const dimensions = (modes[modeBox.currentIndex] ?? currentMode).split("@")[0].split("x").map(Number);
        return options.sort((a, b) => a - b).filter(scale =>
            dimensions.every(size => Math.abs(size / scale - Math.round(size / scale)) < 0.01));
    }
    readonly property int scaleIndex: {
        const desired = scales.findIndex(scale => Math.abs(scale - desiredScale) < 0.001);
        return desired >= 0 ? desired : scales.indexOf(1);
    }

    function reset(): void {
        const resolution = monitor ? monitor.width + "x" + monitor.height + "@" : "";
        const matching = modes.findIndex(mode => mode.startsWith(resolution)
            && Math.abs(Number(mode.split("@")[1]) - Number(details.refreshRate)) < 0.2);
        modeBox.currentIndex = matching < 0 ? 0 : matching;
        desiredScale = monitor?.scale ?? 1;
        rotationBox.currentIndex = Number(details.transform ?? 0);
    }

    visible: !!monitor
    enabled: editable
    onMonitorChanged: Qt.callLater(reset)
    Component.onCompleted: reset()

    PanelText { text: "Modo de " + (editor.monitor?.name ?? ""); font.bold: true }
    ComboBox {
        id: modeBox
        Layout.fillWidth: true
        Accessible.name: "Resolução e taxa de atualização"
        model: editor.modes.map(mode => mode.replace("x", " × ").replace("@", " @ ") + " Hz")
    }
    RowLayout {
        Layout.fillWidth: true
        ComboBox {
            id: scaleBox
            Layout.fillWidth: true
            Accessible.name: "Escala da tela"
            model: editor.scales.map(scale => scale + "×")
            currentIndex: editor.scaleIndex
            onActivated: index => editor.desiredScale = editor.scales[index]
        }
        ComboBox {
            id: rotationBox
            Layout.fillWidth: true
            Accessible.name: "Rotação da tela"
            model: ["Normal", "90°", "180°", "270°", "Espelhada",
                "Espelhada 90°", "Espelhada 180°", "Espelhada 270°"]
        }
    }

    StatusButton {
        text: "Testar modo de vídeo"
        enabled: modeBox.currentIndex >= 0 && scaleBox.currentIndex >= 0
        onClicked: editor.preview(editor.modes[modeBox.currentIndex],
            String(Number(editor.scales[scaleBox.currentIndex]).toFixed(5)), rotationBox.currentIndex)
    }
}
