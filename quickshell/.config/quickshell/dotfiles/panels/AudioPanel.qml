pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import ".."

ColumnLayout {
    id: audio

    readonly property var outputs: Pipewire.nodes.values.filter(node => node.type === PwNodeType.AudioSink)
    readonly property var inputs: Pipewire.nodes.values.filter(node =>
        node.type === PwNodeType.AudioSource && !node.name.endsWith(".monitor"))
    readonly property var playback: Pipewire.nodes.values.filter(node => node.type === PwNodeType.AudioOutStream && node.audio)
    readonly property var recording: Pipewire.nodes.values.filter(node => node.type === PwNodeType.AudioInStream && node.audio)
    property bool mixer: false

    function applicationName(node: PwNode): string {
        return node?.properties["application.name"] || node?.properties["media.name"]
            || node?.nickname || node?.description || node?.name || "Aplicativo";
    }

    // Use plain values in the repeater. PipeWire can delete nodes when a
    // stream disappears, and Qt's model may still hold the previous rows.
    function rows(nodes: var): var {
        return nodes.map(node => ({id: node.id, name: node.name}));
    }

    function streamFor(row: var): PwNode {
        return Pipewire.nodes.values.find(node => node.id === row.id && node.name === row.name) ?? null;
    }

    PwObjectTracker {
        objects: audio.mixer ? audio.playback.concat(audio.recording)
            : [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource].filter(Boolean)
    }

    RowLayout {
        Layout.fillWidth: true

        StatusButton {
            Layout.fillWidth: true
            text: "Dispositivos"
            highlighted: !audio.mixer
            onClicked: audio.mixer = false
        }
        StatusButton {
            Layout.fillWidth: true
            text: "Mixer por aplicativo"
            highlighted: audio.mixer
            onClicked: audio.mixer = true
        }
    }

    ColumnLayout {
        visible: !audio.mixer
        Layout.fillWidth: true

        PanelText { text: "Saída de áudio"; font.bold: true }
        ComboBox {
            Layout.fillWidth: true
            enabled: audio.outputs.length > 0
            model: audio.outputs.map(node => node.description || node.nickname || node.name)
            currentIndex: audio.outputs.indexOf(Pipewire.defaultAudioSink)
            displayText: currentText || "Nenhuma saída selecionada"
            onActivated: index => Pipewire.preferredDefaultAudioSink = audio.outputs[index]
            Accessible.name: "Saída de áudio"
        }
        VolumeControl {
            Layout.fillWidth: true
            label: "Volume da saída"
            node: Pipewire.defaultAudioSink
            showLabel: false
        }

        PanelText { text: "Entrada de áudio"; font.bold: true }
        ComboBox {
            Layout.fillWidth: true
            enabled: audio.inputs.length > 0
            model: audio.inputs.map(node => node.description || node.nickname || node.name)
            currentIndex: audio.inputs.indexOf(Pipewire.defaultAudioSource)
            displayText: currentText || "Nenhuma entrada selecionada"
            onActivated: index => Pipewire.preferredDefaultAudioSource = audio.inputs[index]
            Accessible.name: "Entrada de áudio"
        }
        VolumeControl {
            Layout.fillWidth: true
            label: "Volume do microfone"
            node: Pipewire.defaultAudioSource
            showLabel: false
        }
    }

    ColumnLayout {
        visible: audio.mixer
        Layout.fillWidth: true

        PanelText { text: "Reprodução"; font.bold: true }
        PanelText { visible: audio.playback.length === 0; text: "Nenhum aplicativo reproduzindo áudio."; color: Theme.muted }
        Repeater {
            model: audio.mixer ? audio.rows(audio.playback) : []
            VolumeControl {
                required property var modelData
                Layout.fillWidth: true
                label: audio.applicationName(node)
                node: audio.streamFor(modelData)
                visible: node !== null
            }
        }

        PanelText { text: "Captura"; font.bold: true }
        PanelText { visible: audio.recording.length === 0; text: "Nenhum aplicativo capturando áudio."; color: Theme.muted }
        Repeater {
            model: audio.mixer ? audio.rows(audio.recording) : []
            VolumeControl {
                required property var modelData
                Layout.fillWidth: true
                label: audio.applicationName(node)
                node: audio.streamFor(modelData)
                visible: node !== null
            }
        }
    }

    StatusButton { text: "Áudio avançado"; onClicked: Desktop.app(["pavucontrol"]) }
}
