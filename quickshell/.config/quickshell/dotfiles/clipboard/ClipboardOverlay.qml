pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."

PanelWindow {
    id: overlay

    readonly property string utility: Desktop.home + "/.local/bin/dotfiles-clipboard"
    property ShellScreen targetScreen: null
    property bool opened: false
    property var entries: []
    property bool confirmClear: false
    property string failure: ""
    property string operation: ""

    screen: targetScreen ?? Desktop.focusedScreen
    visible: opened && !!targetScreen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "dotfiles-clipboard"

    function toggle(): void {
        if (opened) {
            closeGallery();
            return;
        }
        targetScreen = Desktop.focusedScreen;
        if (!targetScreen)
            return;
        Desktop.panel = "";
        opened = true;
        reload();
    }

    function closeGallery(): void {
        opened = false;
        entries = [];
        failure = "";
        confirmClear = false;
    }

    function reload(): void {
        if (opened && !loadEntries.running) {
            failure = "";
            loadEntries.running = true;
        }
    }

    function act(action: string, identifier: string): void {
        if (mutate.running)
            return;
        operation = action;
        failure = "";
        mutate.command = identifier === "" ? [utility, action] : [utility, action, identifier];
        mutate.running = true;
    }

    onTargetScreenChanged: if (!targetScreen) closeGallery()

    HyprlandFocusGrab {
        active: overlay.visible && !!Hyprland.focusedMonitor
        windows: [overlay]
        onCleared: overlay.closeGallery()
    }

    Process {
        id: loadEntries
        command: [overlay.utility, "list"]
        stdout: StdioCollector {
            id: records
        }
        onExited: code => {
            if (!overlay.opened)
                return;
            if (code === 0) {
                try {
                    overlay.entries = JSON.parse(records.text);
                } catch (error) {
                    overlay.failure = "Não foi possível ler o histórico.";
                }
            } else {
                overlay.failure = "Não foi possível carregar o histórico.";
            }
        }
    }

    Process {
        id: mutate
        onExited: code => {
            if (code === 0 && overlay.operation === "copy")
                overlay.closeGallery();
            else if (code === 0) {
                overlay.confirmClear = false;
                overlay.reload();
            } else if (overlay.opened) {
                overlay.failure = "Não foi possível concluir a ação.";
            }
        }
    }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.22)
        TapHandler {
            onTapped: point => {
                if (!card.contains(card.mapFromItem(backdrop, point.position.x, point.position.y)))
                    overlay.closeGallery();
            }
        }
    }

    Loader {
        id: card
        active: overlay.opened
        anchors.centerIn: parent
        width: Math.max(0, Math.min(650, parent.width - 32))
        height: Math.max(0, Math.min(550, parent.height - 32))
        sourceComponent: Rectangle {
            color: Theme.background
            border.color: Theme.accent
            radius: 10

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8
                RowLayout {
                    Layout.fillWidth: true
                    PanelText {
                        Layout.fillWidth: true
                        text: "Área de transferência"
                        font.bold: true
                        color: Theme.accent
                    }
                    StatusButton {
                        visible: overlay.entries.length > 0
                        text: overlay.confirmClear ? "Confirmar limpeza" : "Limpar histórico"
                        onClicked: {
                            if (overlay.confirmClear)
                                overlay.act("wipe", "");
                            else
                                overlay.confirmClear = true;
                        }
                    }
                    StatusButton {
                        text: "×"
                        hint: "Fechar histórico"
                        onClicked: overlay.closeGallery()
                    }
                }

                TextField {
                    id: search
                    focus: true
                    Component.onCompleted: forceActiveFocus()
                    Layout.fillWidth: true
                    placeholderText: "Buscar no histórico"
                    Accessible.name: placeholderText
                    selectByMouse: true
                    color: Theme.text
                    placeholderTextColor: Theme.muted
                    font.family: Theme.fontFamily
                    background: Rectangle { radius: 5; color: Theme.surface }
                    onTextChanged: list.currentIndex = 0
                    Keys.priority: Keys.BeforeItem
                    Keys.onPressed: event => {
                        const entry = list.model[list.currentIndex];
                        if (event.key === Qt.Key_Escape) {
                            if (overlay.confirmClear)
                                overlay.confirmClear = false;
                            else
                                overlay.closeGallery();
                        } else if (event.key === Qt.Key_Up) {
                            list.decrementCurrentIndex();
                        } else if (event.key === Qt.Key_Down) {
                            list.incrementCurrentIndex();
                        } else if (entry && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                            overlay.act("copy", entry.id);
                        } else if (entry && event.key === Qt.Key_Delete && (event.modifiers & Qt.ControlModifier)) {
                            overlay.act("delete", entry.id);
                        } else {
                            return;
                        }
                        event.accepted = true;
                    }
                }

                PanelText {
                    visible: text !== ""
                    color: overlay.failure ? Theme.danger : Theme.muted
                    text: overlay.failure || (loadEntries.running ? "Carregando…" : list.count === 0 ?
                        (search.text ? "Sem resultados." : "Histórico vazio.") : "")
                }

                ListView {
                    id: list
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    clip: true
                    spacing: 4
                    cacheBuffer: 0
                    model: {
                        const query = search.text.trim().toLowerCase();
                        return overlay.entries.filter(entry => entry.preview.toLowerCase().includes(query) ||
                            (entry.image && "imagem".includes(query)));
                    }
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        width: list.width
                        height: modelData.image ? 76 : 38
                        radius: 5
                        color: ListView.isCurrentItem ? Theme.surface : "transparent"
                        border.color: ListView.isCurrentItem ? Theme.accent : "transparent"

                        TapHandler {
                            onTapped: list.currentIndex = row.index
                            onDoubleTapped: overlay.act("copy", row.modelData.id)
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 8
                            Image {
                                id: thumbnail
                                visible: row.modelData.image
                                Layout.preferredHeight: 64
                                Layout.preferredWidth: 106
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                cache: false
                                Process {
                                    running: row.modelData.image
                                    command: [overlay.utility, "preview", row.modelData.id]
                                    stdout: StdioCollector {
                                        onStreamFinished: thumbnail.source = text.trim()
                                    }
                                }
                            }
                            PanelText {
                                Layout.fillWidth: true
                                text: row.modelData.preview || "Item sem prévia"
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                            }
                            StatusButton {
                                text: "Copiar"
                                hint: "Copiar item ao clipboard"
                                onClicked: overlay.act("copy", row.modelData.id)
                            }
                            StatusButton {
                                text: "×"
                                hint: "Excluir este item"
                                onClicked: overlay.act("delete", row.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }
}
