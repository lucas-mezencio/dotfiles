import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import ".."

ColumnLayout {
    PanelText { text: "Nenhum player disponível"; visible: Mpris.players.values.length === 0 }

    Repeater {
        model: Mpris.players

        ColumnLayout {
            id: player
            required property MprisPlayer modelData
            Layout.fillWidth: true

            PanelText {
                Layout.fillWidth: true
                text: (player.modelData.trackTitle || player.modelData.identity)
                    + (player.modelData.trackArtist ? " — " + player.modelData.trackArtist : "")
                wrapMode: Text.Wrap
            }
            RowLayout {
                StatusButton { text: "Anterior"; enabled: player.modelData.canGoPrevious; onClicked: player.modelData.previous() }
                StatusButton {
                    text: player.modelData.isPlaying ? "Pausar" : "Reproduzir"
                    enabled: player.modelData.canTogglePlaying
                    onClicked: player.modelData.togglePlaying()
                }
                StatusButton { text: "Próxima"; enabled: player.modelData.canGoNext; onClicked: player.modelData.next() }
            }
        }
    }
}
