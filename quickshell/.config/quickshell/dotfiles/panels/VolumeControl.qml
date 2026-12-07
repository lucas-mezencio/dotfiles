import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import ".."

ColumnLayout {
    id: control

    required property string label
    required property PwNode node
    property bool showLabel: true

    PanelText {
        visible: control.showLabel
        Layout.fillWidth: true
        elide: Text.ElideRight
        text: control.label
    }

    RowLayout {
        Layout.fillWidth: true
        enabled: !!control.node?.ready && !!control.node?.audio

        StatusButton {
            text: control.node?.audio?.muted ? "Ativar" : "Silenciar"
            hint: text + " · " + control.label
            onClicked: control.node.audio.muted = !control.node.audio.muted
        }
        Slider {
            Layout.fillWidth: true
            from: 0
            to: 1
            stepSize: 0.05
            Accessible.name: control.label
            value: control.node?.audio?.volume ?? 0
            onMoved: control.node.audio.volume = value
        }
        PanelText { text: Math.round((control.node?.audio?.volume ?? 0) * 100) + "%" }
    }
}
