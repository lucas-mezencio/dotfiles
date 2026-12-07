import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import ".."

PanelWindow {
    id: overlay

    readonly property string utility: Desktop.home + "/.local/bin/dotfiles-capture"
    property ShellScreen targetScreen: null
    property bool requested: false
    property string destination: "both"
    property string preview: ""
    property var boxes: []

    screen: targetScreen ?? Desktop.focusedScreen
    visible: preview !== "" && !!targetScreen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "dotfiles-capture"

    function toggle(output: string): void {
        if (requested || preview !== "") {
            cancel();
            return;
        }
        if (prepare.running)
            return;
        targetScreen = Desktop.focusedScreen;
        if (!targetScreen) {
            Quickshell.execDetached([utility, "capture", "smart", output]);
            return;
        }
        requested = true;
        destination = output;
        prepare.command = [utility, "prepare", targetScreen.name];
        prepare.running = true;
    }

    function cancel(): void {
        requested = false;
        const image = preview;
        preview = "";
        boxes = [];
        if (image !== "")
            Quickshell.execDetached([utility, "cancel", image]);
    }

    function accept(box: var): void {
        const image = preview;
        preview = "";
        boxes = [];
        requested = false;
        if (image !== "")
            Quickshell.execDetached([utility, "finish", image, destination,
                ...[box.x, box.y, box.width, box.height, width, height].map(String)]);
    }

    onTargetScreenChanged: if (!targetScreen) cancel()
    onVisibleChanged: if (visible) keys.forceActiveFocus()

    Process {
        id: prepare
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text);
                    if (!overlay.requested || !overlay.targetScreen) {
                        Quickshell.execDetached([overlay.utility, "cancel", result.image]);
                        return;
                    }
                    overlay.boxes = result.windows;
                    overlay.preview = result.image;
                } catch (error) {
                    if (overlay.requested)
                        Quickshell.execDetached([overlay.utility, "capture", "smart", overlay.destination]);
                    overlay.requested = false;
                }
            }
        }
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: overlay.cancel()
        Keys.onReturnPressed: overlay.accept(pointer.selection)
        Keys.onEnterPressed: overlay.accept(pointer.selection)

        Image {
            anchors.fill: parent
            cache: false
            source: overlay.preview === "" ? "" :
                "file://" + overlay.preview.split("/").map(encodeURIComponent).join("/")
            onStatusChanged: if (status === Image.Error) overlay.cancel()
        }

        MouseArea {
            id: pointer
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.CrossCursor
            property real startX: 0
            property real startY: 0
            readonly property real cursorX: Math.max(0, Math.min(width, mouseX))
            readonly property real cursorY: Math.max(0, Math.min(height, mouseY))
            readonly property bool dragging: (pressedButtons & Qt.LeftButton) !== 0 &&
                (Math.abs(cursorX - startX) >= 4 || Math.abs(cursorY - startY) >= 4)
            readonly property rect selection: {
                if (dragging) {
                    return Qt.rect(Math.min(cursorX, startX), Math.min(cursorY, startY),
                        Math.abs(cursorX - startX), Math.abs(cursorY - startY));
                }
                let best = Qt.rect(0, 0, width, height);
                for (const box of overlay.boxes) {
                    const x = Math.max(0, box[0]);
                    const y = Math.max(0, box[1]);
                    const right = Math.min(width, box[0] + box[2]);
                    const bottom = Math.min(height, box[1] + box[3]);
                    if (x <= cursorX && cursorX < right && y <= cursorY && cursorY < bottom &&
                            (right - x) * (bottom - y) < best.width * best.height)
                        best = Qt.rect(x, y, right - x, bottom - y);
                }
                return best;
            }

            onPressed: mouse => {
                if (mouse.button === Qt.RightButton) {
                    overlay.cancel();
                    return;
                }
                startX = cursorX;
                startY = cursorY;
            }
            onReleased: mouse => {
                if (mouse.button !== Qt.LeftButton)
                    return;
                const dx = Math.abs(cursorX - startX);
                const dy = Math.abs(cursorY - startY);
                overlay.accept((dx >= 4 || dy >= 4)
                    ? Qt.rect(Math.min(cursorX, startX), Math.min(cursorY, startY), dx, dy)
                    : selection);
            }
        }

        Rectangle {
            x: pointer.selection.x
            y: pointer.selection.y
            width: pointer.selection.width
            height: pointer.selection.height
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
        }
        Repeater {
            model: {
                const selected = pointer.selection;
                const right = selected.x + selected.width;
                const bottom = selected.y + selected.height;
                return [
                    Qt.rect(0, 0, keys.width, selected.y),
                    Qt.rect(0, bottom, keys.width, keys.height - bottom),
                    Qt.rect(0, selected.y, selected.x, selected.height),
                    Qt.rect(right, selected.y, keys.width - right, selected.height)
                ];
            }
            Rectangle {
                required property rect modelData
                x: modelData.x
                y: modelData.y
                width: modelData.width
                height: modelData.height
                color: "#70000000"
            }
        }
    }
}
