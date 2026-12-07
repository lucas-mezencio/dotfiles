pragma Singleton
import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Scope {
    id: store

    readonly property int limit: 100
    property bool dnd: false
    property int unread: 0
    property int sequence: 0
    property var history: []
    property var queue: []
    property var live: ({})
    readonly property var groups: {
        const grouped = [];
        const apps = new Map();
        for (const item of queue) {
            if (dnd && !item.urgent)
                continue;
            const previous = apps.get(item.app);
            if (previous) {
                previous.count++;
            } else {
                const group = { entry: item, count: 1 };
                grouped.push(group);
                apps.set(item.app, group);
            }
        }
        return grouped.slice(0, 4);
    }

    function lookup(key: string): var {
        return live[key] ?? null;
    }

    function snapshot(notification: Notification, key: string, previous: var): var {
        const delay = notification.expireTimeout;
        const expires = delay === 0 ? 0 : Date.now() + (delay < 0 ? 5500 : delay);
        return {
            key: key, date: previous?.date ?? Date.now(),
            app: notification.appName || "Notificação",
            summary: notification.summary, body: notification.body,
            icon: notification.appIcon,
            urgent: notification.urgency === NotificationUrgency.Critical,
            expires: expires
        };
    }

    function refresh(notification: Notification): void {
        const key = Object.keys(live).find(key => live[key] === notification);
        if (!key)
            return;
        const previous = history.find(entry => entry.key === key);
        const item = snapshot(notification, key, previous);
        if (previous) {
            history = history.map(entry => entry.key === key ? item : entry);
            save();
        }
        queue = queue.map(entry => entry.key === key ? item : entry);
    }

    function receive(notification: Notification): void {
        sequence++;
        const key = Date.now() + "-" + sequence;
        const item = snapshot(notification, key, null);
        const next = Object.assign({}, live);
        next[key] = notification;
        live = next;
        notification.tracked = true;
        notification.closed.connect(() => {
            const active = Object.assign({}, live);
            delete active[key];
            live = active;
            queue = queue.filter(entry => entry.key !== key);
        });
        if (!notification.transient) {
            const replaced = history.slice(limit - 1);
            history = [item].concat(history.slice(0, limit - 1));
            for (const entry of replaced)
                lookup(entry.key)?.expire();
            unread++;
            save();
        }
        if (!dnd || item.urgent)
            queue = [item].concat(queue);
        else if (notification.transient)
            notification.expire();
    }

    function dismiss(key: string): void {
        lookup(key)?.dismiss();
        queue = queue.filter(entry => entry.key !== key);
    }

    function dismissToasts(): void {
        for (const item of queue)
            dismiss(item.key);
    }

    function remove(key: string): void {
        dismiss(key);
        history = history.filter(entry => entry.key !== key);
        save();
    }

    function clear(): void {
        for (const key of Object.keys(live))
            dismiss(key);
        history = [];
        unread = 0;
        save();
    }

    function save(): void {
        stateFile.setText(JSON.stringify({ dnd: dnd, history: history }) + "\n");
    }

    onDndChanged: {
        if (dnd) {
            const hidden = queue.filter(entry => !entry.urgent);
            queue = queue.filter(entry => entry.urgent);
            for (const item of hidden) {
                if (lookup(item.key)?.transient)
                    lookup(item.key).expire();
            }
        }
        if (stateFile.initialized)
            save();
    }

    FileView {
        id: stateFile
        property bool initialized: false
        path: (Quickshell.env("STATE_DIRECTORY") || Desktop.stateHome + "/dotfiles-quickshell") + "/notifications.json"
        blockLoading: true
        printErrors: false
        atomicWrites: true
        onSaveFailed: error => console.warn("Não foi possível salvar o histórico:", error)
    }

    Component.onCompleted: {
        const raw = stateFile.text();
        if (raw) {
            try {
                const state = JSON.parse(raw);
                dnd = state.dnd === true;
                if (Array.isArray(state.history))
                    history = state.history.filter(entry => entry && typeof entry.key === "string").slice(0, limit);
            } catch (error) {
                console.warn("Histórico de notificações inválido:", error);
            }
        }
        stateFile.initialized = true;
    }

    Timer {
        interval: 250
        running: store.queue.length > 0
        repeat: true
        onTriggered: {
            const now = Date.now();
            const expired = store.queue.filter(item => item.expires > 0 && item.expires <= now);
            if (expired.length > 0) {
                store.queue = store.queue.filter(item => !expired.includes(item));
                for (const item of expired) {
                    if (store.lookup(item.key)?.transient)
                        store.lookup(item.key).expire();
                }
            }
        }
    }

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        persistenceSupported: true
        imageSupported: true
        onNotification: notification => store.receive(notification)
    }

    Instantiator {
        model: server.trackedNotifications

        Connections {
            required property Notification modelData
            target: modelData
            function onSummaryChanged(): void { store.refresh(modelData); }
            function onBodyChanged(): void { store.refresh(modelData); }
            function onActionsChanged(): void { store.refresh(modelData); }
        }
    }
}
