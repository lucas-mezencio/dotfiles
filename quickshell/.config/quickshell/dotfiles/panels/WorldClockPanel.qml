import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."

ColumnLayout {
    Repeater {
        model: BarLayout.cities

        RowLayout {
            id: city
            required property var modelData
            property string time: ""

            PanelText { Layout.fillWidth: true; text: city.modelData.name }
            PanelText { text: city.time; color: Theme.accent }

            Process {
                id: timeProcess
                command: ["date", "+%H:%M"]
                environment: ({ TZ: city.modelData.zone })
                stdout: StdioCollector {
                    onStreamFinished: city.time = text.trim()
                }
            }

            Component.onCompleted: timeProcess.running = true
            Connections {
                target: Desktop
                function onDateChanged(): void { timeProcess.running = true; }
            }
        }
    }
}
