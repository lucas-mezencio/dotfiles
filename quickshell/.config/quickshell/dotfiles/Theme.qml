pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: theme

    readonly property color background: palette.background || "#1a1b26"
    readonly property color surface: palette.surface || "#24283b"
    readonly property color text: palette.text || "#a9b1d6"
    readonly property color muted: palette.muted || "#787fa6"
    readonly property color accent: palette.accent || "#7aa2f7"
    readonly property color danger: palette.danger || "#f7768e"
    readonly property string fontFamily: palette.fontFamily || "JetBrainsMono Nerd Font"
    readonly property var palette: activePalette ?? fallbackPalette
    property string activeContents: ""
    property var activePalette: null
    property var fallbackPalette: ({})

    function parse(contents: string, fallback: var): var {
        try {
            const data = JSON.parse(contents);
            return data && typeof data === "object" ? data : fallback;
        } catch (error) {
            console.warn("Tema inválido:", error);
            return fallback;
        }
    }

    FileView {
        id: active
        path: Desktop.configHome + "/dotfiles-theme-active/quickshell.json"
        preload: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoadFailed: {
            theme.activeContents = "";
            theme.activePalette = null;
        }
        onLoaded: {
            const contents = text();
            if (contents !== theme.activeContents) {
                theme.activeContents = contents;
                theme.activePalette = theme.parse(contents, null);
            }
        }
    }

    // The active path is swapped atomically as a directory symlink. A watcher
    // on the old JSON inode can miss that swap if IPC is unavailable.
    Timer {
        running: true
        repeat: true
        interval: 2500
        onTriggered: active.reload()
    }

    FileView {
        path: Desktop.configHome + "/dotfiles/theme/quickshell.json"
        preload: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoadFailed: theme.fallbackPalette = ({})
        onLoaded: theme.fallbackPalette = theme.parse(text(), {})
    }

    IpcHandler {
        target: "theme"
        function reload(): void { active.reload(); }
    }
}
