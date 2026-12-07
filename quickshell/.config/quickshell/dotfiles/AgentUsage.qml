pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: usage

    property var snapshots: []
    readonly property var readers: snapshots.map(snapshot => ({
        name: snapshot.name,
        sessionTokens: snapshot.sessionTokens,
        limitsUpdated: snapshot.limitsUpdated,
        windows: snapshot.windows.filter(window => window.reset * 1000 > Desktop.date.getTime())
    })).filter(snapshot => snapshot.sessionTokens != null || snapshot.windows.length > 0)
    readonly property var primary: readers[0] ?? null

    Process {
        id: readUsage
        command: [Desktop.home + "/.local/bin/dotfiles-agent-usage"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text);
                    usage.snapshots = Array.isArray(parsed) ? parsed : [];
                } catch (_) {
                    usage.snapshots = [];
                }
            }
        }
    }

    Timer {
        running: Desktop.panel === "agents" || BarLayout.right.includes("agents") || BarLayout.left.includes("agents")
            || BarLayout.centerBegin.includes("agents") || BarLayout.centerEnd.includes("agents")
            || BarLayout.center.includes("agents")
        repeat: true
        interval: 45000
        triggeredOnStart: true
        onTriggered: readUsage.running = true
    }
}
