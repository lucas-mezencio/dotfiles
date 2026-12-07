import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."

ColumnLayout {
    id: weather

    readonly property var location: BarLayout.weatherLocation
    property string report: ""

    PanelText {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: weather.location?.name || "Configure a cidade em BarLayout.qml."
    }
    StatusButton {
        text: forecast.running ? "Consultando…" : "Consultar previsão"
        enabled: weather.location !== null && !forecast.running
        onClicked: forecast.running = true
    }
    PanelText {
        visible: text.length > 0
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: weather.report
    }

    Process {
        id: forecast
        command: ["curl", "--fail", "--silent", "--max-time", "10", "--get",
            "--data-urlencode", "latitude=" + weather.location?.latitude,
            "--data-urlencode", "longitude=" + weather.location?.longitude,
            "--data-urlencode", "current=temperature_2m,apparent_temperature",
            "--data-urlencode", "daily=precipitation_probability_max",
            "--data-urlencode", "timezone=auto", "--data-urlencode", "forecast_days=1",
            "https://api.open-meteo.com/v1/forecast"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    weather.report = data.current.temperature_2m + " °C"
                        + "\nSensação: " + data.current.apparent_temperature + " °C"
                        + "\nChance de chuva hoje: " + data.daily.precipitation_probability_max[0] + "%";
                } catch (error) {
                    weather.report = "Previsão indisponível.";
                }
            }
        }
        onExited: code => {
            if (code !== 0)
                weather.report = "Previsão indisponível.";
        }
    }
}
