import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import ".."

ColumnLayout {
    id: panel

    readonly property var adapters: Bluetooth.adapters.values
    readonly property BluetoothAdapter adapter: adapters.find(candidate => candidate.adapterId === selectedAdapter)
        ?? Bluetooth.defaultAdapter
    readonly property var devices: (adapter?.devices.values ?? [])
        .sort((left, right) => Number(right.connected) - Number(left.connected)
            || Number(right.paired) - Number(left.paired)
            || (left.name || left.address).localeCompare(right.name || right.address))

    property string selectedAdapter: ""
    property BluetoothAdapter ownedScanner: null
    property BluetoothDevice activeDevice: null
    property BluetoothDevice forgetDevice: null
    property string status: ""
    property string promptKind: ""
    property bool gotResult: false
    property bool ready: false

    function scan(): void {
        if (!adapter?.enabled)
            return;
        if (ownedScanner && ownedScanner !== adapter)
            stopScan();
        if (!adapter.discovering) {
            adapter.discovering = true;
            ownedScanner = adapter;
        }
        scanTimer.restart();
    }

    function stopScan(): void {
        scanTimer.stop();
        if (ownedScanner)
            ownedScanner.discovering = false;
        ownedScanner = null;
    }

    function pair(device: BluetoothDevice): void {
        activeDevice = device;
        gotResult = false;
        forgetDevice = null;
        status = "Pareando " + device.name + "…";
        pairing.exec([Desktop.home + "/.local/bin/dotfiles-bluetooth-pair", device.dbusPath]);
    }

    function answer(accept: bool): void {
        const value = pin.text;
        pin.clear();
        promptKind = "";
        pairing.write(JSON.stringify({accept, value}) + "\n");
    }

    function cancel(): void {
        pin.clear();
        promptKind = "";
        pairing.write(JSON.stringify({cancel: true}) + "\n");
    }

    function consumePairingEvent(line: string): void {
        let event;
        try {
            event = JSON.parse(line);
        } catch (_) {
            return;
        }
        status = event.message ?? "";
        pin.clear();
        promptKind = event.event === "prompt" ? event.kind : "";
        if (promptKind === "pin" || promptKind === "passkey")
            pin.forceActiveFocus();
        if (event.event === "result") {
            gotResult = true;
            if (event.ok)
                activeDevice?.connect();
        }
    }

    Component.onCompleted: {
        ready = true;
        Qt.callLater(scan);
    }
    Component.onDestruction: {
        if (ownedScanner)
            ownedScanner.discovering = false;
        if (pairing.running)
            cancel();
    }
    onAdapterChanged: {
        if (!ready)
            return;
        stopScan();
        forgetDevice = null;
        Qt.callLater(scan);
    }

    Connections {
        target: panel.adapter

        function onEnabledChanged(): void {
            if (!panel.ready)
                return;
            if (panel.adapter?.enabled)
                Qt.callLater(panel.scan);
            else {
                panel.stopScan();
                if (pairing.running)
                    panel.cancel();
            }
        }
    }

    Timer {
        id: scanTimer
        interval: 18000
        onTriggered: panel.stopScan()
    }

    Process {
        id: pairing
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => panel.consumePairingEvent(line)
        }
        onExited: {
            if (!panel.gotResult)
                panel.status = "O agente de pareamento encerrou antes de concluir.";
            pin.clear();
            panel.promptKind = "";
            panel.activeDevice = null;
        }
    }

    RowLayout {
        Layout.fillWidth: true

        StatusButton {
            enabled: !!panel.adapter && panel.adapter.state !== BluetoothAdapterState.Blocked && !pairing.running
            text: panel.adapter?.enabled ? "Desligar Bluetooth" : "Ligar Bluetooth"
            onClicked: panel.adapter.enabled = !panel.adapter.enabled
        }
        StatusButton {
            visible: panel.adapter?.enabled ?? false
            text: scanTimer.running ? "Parar busca" : "Buscar dispositivos"
            onClicked: scanTimer.running ? panel.stopScan() : panel.scan()
        }
    }

    ComboBox {
        visible: panel.adapters.length > 1
        enabled: !pairing.running
        Layout.fillWidth: true
        model: panel.adapters.map(device => device.name || device.adapterId)
        currentIndex: panel.adapters.indexOf(panel.adapter)
        onActivated: index => panel.selectedAdapter = panel.adapters[index].adapterId
        Accessible.name: "Adaptador Bluetooth"
    }

    PanelText {
        Layout.fillWidth: true
        visible: text.length > 0
        text: !panel.adapter ? "Adaptador indisponível" : panel.adapter.state === BluetoothAdapterState.Blocked
            ? "Adaptador bloqueado no sistema" : panel.status
        wrapMode: Text.Wrap
    }

    RowLayout {
        Layout.fillWidth: true
        visible: pairing.running

        TextField {
            id: pin
            Layout.fillWidth: true
            visible: panel.promptKind === "pin" || panel.promptKind === "passkey"
            maximumLength: panel.promptKind === "passkey" ? 6 : 16
            echoMode: TextInput.Password
            inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData |
                (panel.promptKind === "passkey" ? Qt.ImhDigitsOnly : Qt.ImhNoPredictiveText)
            placeholderText: panel.promptKind === "passkey" ? "Código numérico" : "PIN"
            Accessible.name: placeholderText
            onAccepted: if (text.length > 0) panel.answer(true)
        }
        StatusButton {
            visible: panel.promptKind.length > 0
            enabled: !pin.visible || pin.text.length > 0
            text: "Confirmar"
            onClicked: panel.answer(true)
        }
        StatusButton {
            visible: panel.promptKind === "confirm"
            text: "Recusar"
            onClicked: panel.answer(false)
        }
        StatusButton {
            text: "Cancelar pareamento"
            onClicked: panel.cancel()
        }
    }

    Repeater {
        model: panel.adapter?.enabled ? panel.devices : []

        RowLayout {
            id: row
            required property BluetoothDevice modelData
            Layout.fillWidth: true

            Image {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: Quickshell.iconPath(row.modelData.icon || "bluetooth", true)
                fillMode: Image.PreserveAspectFit
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                PanelText {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: row.modelData.name || row.modelData.address
                }
                PanelText {
                    Layout.fillWidth: true
                    color: Theme.muted
                    text: (row.modelData.connected ? "Conectado"
                        : row.modelData.paired ? "Pareado" : row.modelData.address)
                        + (row.modelData.batteryAvailable ? " · " + Math.round(row.modelData.battery * 100) + "%" : "")
                    elide: Text.ElideRight
                }
            }
            StatusButton {
                enabled: !pairing.running && !row.modelData.blocked && row.modelData.state !== BluetoothDeviceState.Connecting
                    && row.modelData.state !== BluetoothDeviceState.Disconnecting && !row.modelData.pairing
                text: row.modelData.state === BluetoothDeviceState.Connecting ? "Conectando…"
                    : row.modelData.state === BluetoothDeviceState.Disconnecting ? "Desconectando…"
                    : row.modelData.connected ? "Desconectar"
                    : row.modelData.paired ? "Conectar" : "Parear"
                onClicked: {
                    if (row.modelData.connected)
                        row.modelData.disconnect();
                    else if (row.modelData.paired)
                        row.modelData.connect();
                    else
                        panel.pair(row.modelData);
                }
            }
            StatusButton {
                visible: row.modelData.paired
                enabled: !pairing.running && row.modelData.state !== BluetoothDeviceState.Connecting
                    && row.modelData.state !== BluetoothDeviceState.Disconnecting
                text: panel.forgetDevice === row.modelData ? "Confirmar" : "×"
                hint: "Esquecer " + row.modelData.name
                onClicked: {
                    if (panel.forgetDevice === row.modelData) {
                        row.modelData.forget();
                        panel.forgetDevice = null;
                    } else {
                        panel.forgetDevice = row.modelData;
                    }
                }
            }
        }
    }

    PanelText {
        visible: (panel.adapter?.enabled ?? false) && panel.devices.length === 0
        color: Theme.muted
        text: "Nenhum dispositivo encontrado."
    }

    StatusButton {
        text: "Configurações avançadas"
        onClicked: Desktop.app(["blueman-manager"])
    }
}
