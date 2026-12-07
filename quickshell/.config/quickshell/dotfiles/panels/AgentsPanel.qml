import QtQuick
import QtQuick.Layouts
import ".."

ColumnLayout {
    PanelText {
        visible: AgentUsage.readers.length === 0
        text: "Sem dados de consumo nos registros locais."
        color: Theme.muted
    }
    Repeater {
        model: AgentUsage.readers
        ColumnLayout {
            id: reader
            required property var modelData
            Layout.fillWidth: true

            PanelText {
                text: reader.modelData.name
                font.bold: true
            }
            PanelText {
                visible: reader.modelData.sessionTokens != null
                text: "Última sessão registrada · " +
                    Number(reader.modelData.sessionTokens ?? 0).toLocaleString(Qt.locale(), "f", 0) + " tokens"
            }
            Repeater {
                model: reader.modelData.windows
                ColumnLayout {
                    id: limit
                    required property var modelData
                    Layout.fillWidth: true

                    PanelText {
                        text: limit.modelData.minutes % 1440 === 0
                            ? (limit.modelData.minutes / 1440) + " d · " + Math.round(limit.modelData.percent) + "% usados"
                            : limit.modelData.minutes % 60 === 0
                            ? (limit.modelData.minutes / 60) + " h · " + Math.round(limit.modelData.percent) + "% usados"
                            : limit.modelData.minutes + " min · " + Math.round(limit.modelData.percent) + "% usados"
                    }
                    PanelText {
                        color: Theme.muted
                        text: "Renova " + Qt.formatDateTime(new Date(limit.modelData.reset * 1000), "dd/MM HH:mm")
                    }
                }
            }
            PanelText {
                visible: reader.modelData.windows.length === 0
                text: "Sem limite recente nos registros locais."
                color: Theme.muted
            }
            PanelText {
                visible: !!reader.modelData.limitsUpdated && reader.modelData.windows.length > 0
                text: "Leitura local de " +
                    Qt.formatDateTime(new Date((reader.modelData.limitsUpdated ?? 0) * 1000), "dd/MM HH:mm")
                color: Theme.muted
            }
        }
    }
}
