import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import ".."

StatusButton {
    id: button

    required property ShellScreen barScreen
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    text: (muted ? "󰝟" : "󰕾") + " " + Math.round(volume * 100) + "%"
        + (source?.audio?.muted ? " 󰍭" : "")
    hint: "Áudio e microfone"
    onClicked: Desktop.togglePanel("audio", barScreen)

    PwObjectTracker { objects: [button.sink, button.source].filter(node => node !== null) }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: {
            if (button.sink?.audio)
                button.sink.audio.muted = !button.muted;
        }
    }

    WheelHandler {
        onWheel: event => {
            if (button.sink?.audio)
                button.sink.audio.volume = Math.max(0, Math.min(1, button.volume + Math.sign(event.angleDelta.y) * 0.05));
        }
    }
}
