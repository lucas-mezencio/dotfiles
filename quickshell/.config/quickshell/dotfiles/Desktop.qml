pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Scope {
    id: desktop

    readonly property string home: Quickshell.env("HOME")
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || home + "/.local/state"
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(
        screen => screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null
    readonly property alias date: clock.date
    property alias barVisible: state.barVisible
    property string panel: ""
    property ShellScreen panelScreen: null
    property string keyboard: "BR"
    property string keyboardDevice: ""
    property bool recording: false
    property bool nightLight: false
    property bool stayAwake: false
    property bool presentation: false
    property string osdLabel: ""
    property real osdValue: 0
    property ShellScreen osdScreen: null
    property bool osdVisible: false

    function togglePanel(name: string, screen: ShellScreen): void {
        const target = screen ?? focusedScreen;
        if (panel === name && panelScreen === target) {
            panel = "";
        } else {
            panelScreen = target;
            panel = name;
        }
    }

    function run(command: var): void {
        Quickshell.execDetached(command);
    }

    function app(command: var): void {
        run(["uwsm", "app", "--"].concat(command));
    }

    function utility(args: var): void {
        run([home + "/.local/bin/dotfiles-desktop"].concat(args));
    }

    function showOsd(label: string, value: real, screen: ShellScreen): void {
        osdLabel = label;
        osdValue = Math.max(0, Math.min(1, value));
        osdScreen = screen ?? focusedScreen;
        osdVisible = true;
        osdTimer.restart();
    }

    function setNightLight(): void {
        if (!nightCommand.running) {
            nightCommand.command = nightLight
                ? ["hyprctl", "hyprsunset", "identity"]
                : ["hyprctl", "hyprsunset", "temperature", "4000"];
            nightCommand.running = true;
        }
    }

    function toggleStayAwake(): void {
        stayAwake = !stayAwake;
    }

    function togglePresentation(): void {
        presentation = !presentation;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PersistentProperties {
        id: state
        reloadableId: "dotfiles-desktop-state"
        property bool barVisible: true
    }

    Timer {
        id: osdTimer
        interval: 1500
        onTriggered: desktop.osdVisible = false
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout")
                desktop.keyboard = event.parse(2)[1] || "BR";
        }
    }

    Process {
        command: ["hyprctl", "-j", "devices"]
        running: !!Hyprland.requestSocketPath
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const keyboards = JSON.parse(text).keyboards;
                    const main = keyboards.find(device => device.main) || keyboards[0];
                    desktop.keyboard = main?.active_keymap || desktop.keyboard;
                    desktop.keyboardDevice = main?.name || "";
                } catch (error) {
                    console.warn("Layout inicial do teclado indisponível:", error);
                }
            }
        }
    }

    Process {
        id: nightCommand
        onExited: code => {
            if (code === 0)
                desktop.nightLight = !desktop.nightLight;
        }
    }

    Process {
        id: recorder
        command: ["systemctl", "--user", "is-active", "--quiet", "dotfiles-recording.service"]
        onExited: code => desktop.recording = code === 0
    }

    Timer {
        running: !!Hyprland.requestSocketPath
        repeat: true
        interval: 1800
        triggeredOnStart: true
        onTriggered: recorder.running = true
    }
}
