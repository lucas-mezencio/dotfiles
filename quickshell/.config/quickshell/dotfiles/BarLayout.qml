pragma Singleton
import QtQml

QtObject {
    readonly property int height: 26
    readonly property int spacing: 3
    readonly property bool notifications: true
    readonly property bool osd: true
    readonly property bool dock: false
    readonly property list<string> dockApps: []
    readonly property bool reminders: true
    readonly property string clockFormat: "dddd HH:mm"
    readonly property string clockAlternateFormat: "d MMMM yyyy"
    readonly property var weatherLocation: ({ name: "São Paulo", latitude: -23.55, longitude: -46.63 })
    readonly property var cities: [
        { name: "São Paulo", zone: "America/Sao_Paulo" },
        { name: "London", zone: "Europe/London" },
        { name: "Dubai", zone: "Asia/Dubai" },
        { name: "Tokyo", zone: "Asia/Tokyo" },
        { name: "Los Angeles", zone: "America/Los_Angeles" }
    ]

    readonly property list<string> left: ["menu", "workspaces"]
    readonly property list<string> centerBegin: ["indicators"]
    readonly property list<string> center: ["clock"]
    readonly property list<string> centerEnd: ["worldClock", "weather"]
    readonly property list<string> right: [
        "tray", "keyboard", "agents", "bluetooth", "network", "microphone", "audio",
        "monitors", "power"
    ]
}
