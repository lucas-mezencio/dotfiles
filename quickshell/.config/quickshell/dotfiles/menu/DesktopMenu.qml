import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."
import "Catalog.js" as Catalog

PanelWindow {
    id: menu

    property string entryRoute: ""
    property string pendingRoute: ""
    property ShellScreen targetScreen: null
    property var capabilities: []
    property var customEntries: []
    property var themes: []
    property var captureArgs: []
    readonly property var catalog: Catalog.catalog(available, DesktopEntries.applications.values, themes, customEntries)
    readonly property var available: capabilities.concat(
        BarLayout.notifications ? ["notifications"] : [],
        BarLayout.reminders ? ["reminders"] : [],
        BarLayout.weatherLocation !== null ? ["weather"] : []
    )
    readonly property string themeCommand: Desktop.home + "/.local/bin/dotfiles-theme"

    function toggle(route: string): void {
        const target = Desktop.focusedScreen;
        const requested = route || "root";
        if (entryRoute === requested && visible && targetScreen === target) {
            hideMenu();
            return;
        }
        Desktop.panel = "";
        targetScreen = target;
        entryRoute = requested;
        const routeExists = requested === "root" || catalog.some(row => row.id === requested && row.group);
        pendingRoute = routeExists ? "" : requested;
        view.open(routeExists ? requested : "root");
        probe.running = true;
    }

    function hideMenu(): void {
        entryRoute = "";
        pendingRoute = "";
    }

    function execute(item: var): void {
        const target = targetScreen;
        hideMenu();
        if (item.panel)
            Desktop.togglePanel(item.panel, target);
        else if (item.appId)
            Desktop.app([Catalog.desktopId(item.appId)]);
        else if (item.command)
            Desktop.run(item.command);
        else if (item.tool === "desktop") {
            if (item.args[0] === "screenshot") {
                captureArgs = item.args;
                captureDelay.restart();
            } else {
                Desktop.utility(item.args);
            }
        } else if (item.tool === "theme" || item.tool === "apps") {
            const command = Desktop.home + "/.local/bin/dotfiles-" + item.tool;
            commandProcess.exec([command, ...item.args]);
        } else if (item.toggle === "bar")
            Desktop.barVisible = !Desktop.barVisible;
        else if (item.toggle === "dnd")
            Notifications.dnd = !Notifications.dnd;
        else if (item.toggle === "nightLight")
            Desktop.setNightLight();
        else if (item.toggle === "stayAwake")
            Desktop.toggleStayAwake();
        else if (item.toggle === "presentation")
            Desktop.togglePresentation();
    }

    screen: targetScreen ?? Desktop.focusedScreen
    visible: entryRoute !== "" && !!screen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "dotfiles-menu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    HyprlandFocusGrab {
        active: menu.visible && !!Hyprland.focusedMonitor
        windows: [menu]
        onCleared: menu.hideMenu()
    }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.22)
        TapHandler {
            onTapped: point => {
                if (!view.contains(view.mapFromItem(backdrop, point.position.x, point.position.y)))
                    menu.hideMenu();
            }
        }
    }

    MenuView {
        id: view
        anchors.centerIn: parent
        width: Math.min(530, Math.max(0, parent.width - 32))
        height: Math.min(desiredHeight, Math.max(0, parent.height - 32))
        focus: true
        catalog: menu.catalog
        onDismissed: menu.hideMenu()
        onInvoked: item => menu.execute(item)
    }

    FileView {
        id: custom
        path: Desktop.configHome + "/dotfiles/menu.json"
        preload: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoadFailed: menu.customEntries = []
        onLoaded: {
            try {
                const rows = JSON.parse(text());
                menu.customEntries = Array.isArray(rows) ? rows : [];
            } catch (error) {
                console.warn("dotfiles/menu.json:", error);
            }
        }
    }

    Process {
        id: probe
        command: [Desktop.home + "/.local/bin/dotfiles-desktop", "menu-capabilities"]
        stdout: StdioCollector {
            onStreamFinished: {
                menu.capabilities = text.trim().split(/\s+/);
                if (menu.pendingRoute && view.route === "root" &&
                        menu.catalog.some(row => row.id === menu.pendingRoute && row.group))
                    view.open(menu.pendingRoute);
                menu.pendingRoute = "";
                if (menu.capabilities.includes("themes"))
                    listThemes.running = true;
                else
                    menu.themes = [];
            }
        }
    }

    Process {
        id: listThemes
        command: [menu.themeCommand, "list", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const rows = JSON.parse(text);
                    menu.themes = Array.isArray(rows) ? rows : [];
                } catch (_) {
                    menu.themes = [];
                }
            }
        }
    }

    Process {
        id: commandProcess
        onExited: code => {
            if (code !== 0)
                Desktop.run(["notify-send", "Ação do menu", errorOutput.text.trim() || "Não foi possível aplicar a alteração."]);
        }
        stderr: StdioCollector { id: errorOutput }
    }

    Timer {
        id: captureDelay
        // A superfície precisa sair do quadro antes de o grim capturar.
        interval: 120
        onTriggered: Desktop.utility(menu.captureArgs)
    }
}
