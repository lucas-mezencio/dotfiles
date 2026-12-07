import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import ".."

ColumnLayout {
    id: arrangement

    readonly property string profile: Quickshell.env("DOTFILES_MONITOR_PROFILE") ?? ""
    readonly property var screens: Hyprland.monitors.values.filter(monitor => {
        const mirror = monitor.lastIpcObject.mirrorOf;
        return monitor.width > 0 && monitor.height > 0 &&
            (!mirror || mirror === "none") && !monitor.lastIpcObject.disabled;
    }).map(monitor => {
        const rotated = Number(monitor.lastIpcObject.transform ?? 0) % 2 === 1;
        return {
            name: monitor.name, x: monitor.x, y: monitor.y,
            w: Math.round((rotated ? monitor.height : monitor.width) / monitor.scale),
            h: Math.round((rotated ? monitor.width : monitor.height) / monitor.scale)
        };
    })
    property string selectedName: ""
    property string anchorName: ""
    property string result: ""
    property int remaining: 0
    readonly property string selected: screens.find(screen => screen.name === selectedName)?.name
        ?? screens[0]?.name ?? ""
    readonly property HyprlandMonitor selectedMonitor: Hyprland.monitors.values.find(
        monitor => monitor.name === selected) ?? null
    readonly property var anchorsForSelected: screens.filter(screen => screen.name !== selected)
    readonly property string reference: anchorsForSelected.find(screen => screen.name === anchorName)?.name
        ?? anchorsForSelected[0]?.name ?? ""
    readonly property int minX: screens.length ? Math.min(...screens.map(screen => screen.x)) : 0
    readonly property int minY: screens.length ? Math.min(...screens.map(screen => screen.y)) : 0
    readonly property int layoutWidth: screens.length
        ? Math.max(1, ...screens.map(screen => screen.x + screen.w - minX)) : 1
    readonly property int layoutHeight: screens.length
        ? Math.max(1, ...screens.map(screen => screen.y + screen.h - minY)) : 1

    visible: profile === "desktop" || profile === "generic"
    enabled: !apply.running

    function send(args: var): void {
        result = "";
        apply.command = [Desktop.home + "/.local/bin/dotfiles-monitor-position"].concat(args);
        apply.running = true;
    }

    function checkPreview(): void {
        if (visible && !apply.running && !status.running)
            status.running = true;
    }

    function drop(monitor: var, dx: real, dy: real): void {
        if (map.factor <= 0 || Math.hypot(dx, dy) < 4)
            return;
        const x = monitor.x + monitor.w / 2 + dx / map.factor;
        const y = monitor.y + monitor.h / 2 + dy / map.factor;
        let nearest = null;
        let distance = Infinity;
        for (const screen of screens) {
            if (screen.name === monitor.name)
                continue;
            const difference = Math.hypot(x - screen.x - screen.w / 2, y - screen.y - screen.h / 2);
            if (difference < distance) {
                nearest = screen;
                distance = difference;
            }
        }
        if (!nearest)
            return;
        const horizontal = (x - nearest.x - nearest.w / 2) / nearest.w;
        const vertical = (y - nearest.y - nearest.h / 2) / nearest.h;
        const direction = Math.abs(horizontal) >= Math.abs(vertical)
            ? (horizontal < 0 ? "left" : "right") : (vertical < 0 ? "above" : "below");
        selectedName = monitor.name;
        anchorName = nearest.name;
        send(["move", selectedName, direction, anchorName]);
    }

    Component.onCompleted: checkPreview()

    PanelText {
        visible: arrangement.screens.length > 1
        text: "Posição dos monitores"
    }

    Rectangle {
        id: map

        readonly property real factor: Math.max(0, Math.min(
            (width - 16) / arrangement.layoutWidth, (height - 16) / arrangement.layoutHeight))
        readonly property real originX: (width - arrangement.layoutWidth * factor) / 2
        readonly property real originY: (height - arrangement.layoutHeight * factor) / 2

        visible: arrangement.screens.length > 1
        enabled: arrangement.remaining === 0
        Layout.fillWidth: true
        implicitHeight: 110
        radius: 4
        color: Theme.surface
        clip: true

        Repeater {
            model: arrangement.screens

            StatusButton {
                id: display
                required property var modelData

                x: map.originX + (modelData.x - arrangement.minX) * map.factor
                    + (drag.active ? drag.activeTranslation.x : 0)
                y: map.originY + (modelData.y - arrangement.minY) * map.factor
                    + (drag.active ? drag.activeTranslation.y : 0)
                z: drag.active ? 1 : 0
                width: modelData.w * map.factor
                height: modelData.h * map.factor
                text: modelData.name
                hint: "Selecionar ou arrastar " + modelData.name
                highlighted: modelData.name === arrangement.selected
                background: Rectangle {
                    radius: 3
                    color: display.highlighted || display.hovered ? Theme.surface : Theme.background
                    border.color: display.highlighted || display.activeFocus ? Theme.accent : Theme.muted
                }
                onClicked: {
                    arrangement.anchorName = arrangement.selected;
                    arrangement.selectedName = modelData.name;
                }

                DragHandler {
                    id: drag
                    target: null
                    property vector2d lastTranslation: Qt.vector2d(0, 0)
                    onActiveTranslationChanged: if (active) { lastTranslation = activeTranslation; }
                    onActiveChanged: {
                        if (active)
                            lastTranslation = Qt.vector2d(0, 0);
                        else
                            arrangement.drop(display.modelData, lastTranslation.x, lastTranslation.y);
                    }
                }
            }
        }
    }

    StatusButton {
        visible: arrangement.anchorsForSelected.length > 1
        enabled: arrangement.remaining === 0
        text: "Referência: " + arrangement.reference
        hint: "Escolher o próximo monitor de referência"
        onClicked: {
            const next = arrangement.anchorsForSelected.findIndex(screen => screen.name === arrangement.reference) + 1;
            arrangement.anchorName = arrangement.anchorsForSelected[next % arrangement.anchorsForSelected.length].name;
        }
    }

    RowLayout {
        visible: arrangement.screens.length > 1
        enabled: arrangement.remaining === 0

        Repeater {
            model: [
                ["←", "à esquerda de", "left"], ["→", "à direita de", "right"],
                ["↑", "acima de", "above"], ["↓", "abaixo de", "below"]
            ]
            StatusButton {
                required property var modelData
                text: modelData[0]
                hint: "Mover " + arrangement.selected + " " + modelData[1] + " " + arrangement.reference
                onClicked: arrangement.send(["move", arrangement.selected, modelData[2], arrangement.reference])
            }
        }
    }

    StatusButton {
        enabled: arrangement.remaining === 0
        text: "Restaurar monitores do perfil"
        onClicked: arrangement.send(["reset"])
    }

    MonitorModeEditor {
        Layout.fillWidth: true
        monitor: arrangement.selectedMonitor
        editable: arrangement.remaining === 0
        onPreview: (mode, scale, transform) => arrangement.send(
            ["preview", arrangement.selected, mode, scale, String(transform)])
    }

    PanelText {
        visible: arrangement.remaining > 0
        text: "Reversão em " + arrangement.remaining + " s"
        color: Theme.accent
    }
    RowLayout {
        visible: arrangement.remaining > 0

        StatusButton { text: "Manter"; onClicked: arrangement.send(["keep"]) }
        StatusButton { text: "Reverter"; onClicked: arrangement.send(["revert"]) }
    }

    PanelText {
        visible: text.length > 0
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: arrangement.result
    }

    Process {
        id: apply
        stderr: StdioCollector { id: errorOutput }
        onExited: exitCode => {
            arrangement.result = exitCode === 0 ? "" :
                (errorOutput.text.trim() || "Não foi possível atualizar as posições.");
            Hyprland.refreshMonitors();
            Qt.callLater(arrangement.checkPreview);
        }
    }

    Timer {
        interval: 750
        repeat: true
        running: arrangement.visible && arrangement.remaining > 0
        onTriggered: arrangement.checkPreview()
    }

    Process {
        id: status
        command: [Desktop.home + "/.local/bin/dotfiles-monitor-position", "status"]
        stdout: StdioCollector { id: statusOutput }
        onExited: code => {
            if (code !== 0 || !/^[0-9]+$/.test(statusOutput.text.trim()))
                return;
            const previous = arrangement.remaining;
            arrangement.remaining = Number(statusOutput.text.trim());
            if (previous > 0 && arrangement.remaining === 0)
                Hyprland.refreshMonitors();
        }
    }
}
