import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import ".."

PanelWindow {
    id: osd

    readonly property PwNode sink: Pipewire.defaultAudioSink
    property var lastVolume: null
    property var lastMute: null

    visible: Desktop.osdVisible
    screen: Desktop.osdScreen ?? Desktop.focusedScreen
    anchors.bottom: true
    margins.bottom: 54
    implicitWidth: 242
    implicitHeight: 58
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "dotfiles-osd"

    PwObjectTracker { objects: osd.sink ? [osd.sink] : [] }

    onSinkChanged: {
        lastVolume = sink?.audio?.volume ?? null;
        lastMute = sink?.audio?.muted ?? null;
    }
    Connections {
        target: osd.sink?.audio ?? null
        function onVolumeChanged(): void {
            const volume = osd.sink.audio.volume;
            if (osd.lastVolume !== null && volume !== osd.lastVolume)
                Desktop.showOsd("Volume", volume, null);
            osd.lastVolume = volume;
        }
        function onMutedChanged(): void {
            const muted = osd.sink.audio.muted;
            if (osd.lastMute !== null && muted !== osd.lastMute)
                Desktop.showOsd(muted ? "Mudo" : "Volume", muted ? 0 : osd.sink.audio.volume, null);
            osd.lastMute = muted;
        }
    }
    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.accent
        radius: 6
        Column {
            anchors { fill: parent; margins: 12 }
            spacing: 5
            PanelText { text: Desktop.osdLabel + " · " + Math.round(Desktop.osdValue * 100) + "%" }
            ProgressBar { width: parent.width; value: Desktop.osdValue }
        }
    }
}
