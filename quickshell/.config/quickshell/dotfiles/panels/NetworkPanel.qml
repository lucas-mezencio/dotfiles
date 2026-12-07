import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Networking
import ".."

ColumnLayout {
    id: panel

    readonly property var wifiDevices: Networking.devices.values.filter(device =>
        device.type === DeviceType.Wifi && device.mode === WifiDeviceMode.Station && device.nmManaged)
    readonly property var wiredDevices: Networking.devices.values.filter(device =>
        device.type === DeviceType.Wired)
    readonly property WifiDevice wifi: wifiDevices.find(device => device.name === selectedInterface)
        ?? wifiDevices.find(device => device.connected) ?? wifiDevices[0] ?? null
    readonly property var networks: (wifi?.networks?.values ?? [])
        .filter(network => network.name.length > 0)
        .sort((left, right) => Number(right.connected) - Number(left.connected)
            || Number(right.known) - Number(left.known)
            || right.signalStrength - left.signalStrength
            || left.name.localeCompare(right.name))
    readonly property string activeInterface: wifi?.connected ? wifi.name
        : wiredDevices.find(device => device.connected)?.name ?? ""

    property string selectedInterface: ""
    property WifiDevice ownedScanner: null
    property WifiNetwork passwordNetwork: null
    property WifiNetwork forgetNetwork: null
    property WifiNetwork pendingNetwork: null
    property string status: ""
    property string addresses: ""
    property bool ready: false

    function supportsPassword(network: WifiNetwork): bool {
        return network.security === WifiSecurityType.WpaPsk
            || network.security === WifiSecurityType.Wpa2Psk
            || network.security === WifiSecurityType.Sae;
    }

    function supportsOpen(network: WifiNetwork): bool {
        return network.security === WifiSecurityType.Open || network.security === WifiSecurityType.Owe;
    }

    function scan(): void {
        if (!wifi || !Networking.wifiEnabled)
            return;
        if (ownedScanner && ownedScanner !== wifi)
            stopScan();
        if (!wifi.scannerEnabled) {
            wifi.scannerEnabled = true;
            ownedScanner = wifi;
        }
        scanTimer.restart();
    }

    function stopScan(): void {
        scanTimer.stop();
        if (ownedScanner)
            ownedScanner.scannerEnabled = false;
        ownedScanner = null;
    }

    function requestConnection(network: WifiNetwork, secret: string): void {
        pendingNetwork = network;
        status = "Conectando a " + network.name + "…";
        connectionTimeout.restart();
        if (secret.length > 0)
            network.connectWithPsk(secret);
        else
            network.connect();
    }

    function selectNetwork(network: WifiNetwork): void {
        if (network.connected) {
            network.disconnect();
            status = "";
            return;
        }
        if (network.known || supportsOpen(network)) {
            requestConnection(network, "");
        } else if (supportsPassword(network)) {
            showPassword(network);
        } else {
            status = "Configure as credenciais desta rede no editor de conexões.";
        }
    }

    function showPassword(network: WifiNetwork): void {
        password.clear();
        passwordNetwork = network;
        password.forceActiveFocus();
    }

    function closePassword(): void {
        password.clear();
        passwordNetwork = null;
    }

    function submitPassword(): void {
        if (!passwordNetwork || !password.text.length)
            return;
        const network = passwordNetwork;
        const secret = password.text;
        closePassword();
        requestConnection(network, secret);
    }

    function clearStatus(): void {
        status = "";
        closePassword();
        forgetNetwork = null;
        pendingNetwork = null;
        connectionTimeout.stop();
    }

    function refreshAddresses(): void {
        if (!activeInterface || addressRead.running)
            return;
        addressRead.requestInterface = activeInterface;
        addressRead.exec(["nmcli", "-t", "-e", "no", "-g", "IP4.ADDRESS,IP6.ADDRESS", "device", "show", activeInterface]);
    }

    onActiveInterfaceChanged: {
        addresses = "";
        if (ready)
            refreshAddresses();
    }

    onWifiChanged: {
        if (!ready)
            return;
        clearStatus();
        stopScan();
        Qt.callLater(scan);
    }
    Component.onCompleted: {
        ready = true;
        Qt.callLater(scan);
        Qt.callLater(refreshAddresses);
    }
    Component.onDestruction: {
        if (ownedScanner)
            ownedScanner.scannerEnabled = false;
    }

    Connections {
        target: Networking

        function onWifiEnabledChanged(): void {
            if (!panel.ready)
                return;
            if (Networking.wifiEnabled)
                Qt.callLater(panel.scan);
            else {
                panel.stopScan();
                panel.clearStatus();
            }
        }
    }

    Connections {
        target: panel.pendingNetwork

        function onConnectedChanged(): void {
            const network = panel.pendingNetwork;
            if (!network?.connected)
                return;
            panel.pendingNetwork = null;
            connectionTimeout.stop();
            panel.status = "Conectado a " + network.name + ".";
        }

        function onConnectionFailed(reason): void {
            const network = panel.pendingNetwork;
            panel.pendingNetwork = null;
            connectionTimeout.stop();
            if (!network)
                return;
            if (reason === ConnectionFailReason.NoSecrets && panel.supportsPassword(network)) {
                panel.status = "Confira a senha da rede.";
                panel.showPassword(network);
            } else if (reason === ConnectionFailReason.WifiNetworkLost) {
                panel.status = "A rede saiu do alcance.";
            } else {
                panel.status = "Não foi possível conectar a " + network.name + ".";
            }
        }
    }

    Timer {
        id: scanTimer
        interval: 12000
        onTriggered: panel.stopScan()
    }

    Timer {
        id: connectionTimeout
        interval: 40000
        onTriggered: {
            panel.status = "A conexão ainda não foi confirmada.";
            panel.pendingNetwork = null;
        }
    }

    Process {
        id: addressRead
        property string requestInterface: ""
        stdout: StdioCollector { id: addressesOutput }
        onExited: exitCode => {
            if (requestInterface !== panel.activeInterface)
                Qt.callLater(panel.refreshAddresses);
            else if (exitCode === 0)
                panel.addresses = addressesOutput.text.trim().split("\n").filter(line => line.length).join(" · ");
        }
    }

    Timer {
        interval: 10000
        repeat: true
        running: panel.activeInterface.length > 0
        onTriggered: panel.refreshAddresses()
    }

    RowLayout {
        Layout.fillWidth: true

        StatusButton {
            enabled: Networking.wifiHardwareEnabled && panel.wifiDevices.length > 0
            text: Networking.wifiEnabled ? "Desligar Wi-Fi" : "Ligar Wi-Fi"
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        StatusButton {
            visible: !!panel.wifi && Networking.wifiEnabled
            enabled: !scanTimer.running
            text: scanTimer.running ? "Buscando redes…" : "Buscar redes"
            onClicked: panel.scan()
        }
    }

    ComboBox {
        visible: panel.wifiDevices.length > 1
        Layout.fillWidth: true
        model: panel.wifiDevices.map(device => device.name)
        currentIndex: panel.wifiDevices.indexOf(panel.wifi)
        onActivated: panel.selectedInterface = currentText
        Accessible.name: "Adaptador Wi-Fi"
    }

    Repeater {
        model: panel.wiredDevices

        PanelText {
            required property var modelData
            Layout.fillWidth: true
            text: "Ethernet · " + modelData.name + " · " + (modelData.connected
                ? (modelData.linkSpeed > 0 ? modelData.linkSpeed + " Mb/s" : "Conectado")
                : "Desconectado")
            wrapMode: Text.Wrap
        }
    }

    PanelText {
        Layout.fillWidth: true
        visible: panel.addresses.length > 0
        text: panel.activeInterface + " · " + panel.addresses
        color: Theme.muted
        wrapMode: Text.WrapAnywhere
    }

    StatusButton {
        visible: Networking.connectivity === NetworkConnectivity.Portal
        text: "Abrir portal de acesso"
        onClicked: Desktop.app(["xdg-open", "http://example.com/"])
    }

    PanelText {
        Layout.fillWidth: true
        visible: text.length > 0
        text: panel.status
        wrapMode: Text.Wrap
    }

    RowLayout {
        Layout.fillWidth: true
        visible: !!panel.passwordNetwork

        TextField {
            id: password
            Layout.fillWidth: true
            echoMode: TextInput.Password
            inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            placeholderText: panel.passwordNetwork ? "Senha de " + panel.passwordNetwork.name : ""
            Accessible.name: placeholderText
            onAccepted: panel.submitPassword()
        }
        StatusButton {
            text: "Conectar"
            enabled: password.text.length > 0
            onClicked: panel.submitPassword()
        }
        StatusButton {
            text: "Cancelar"
            onClicked: panel.closePassword()
        }
    }

    TextField {
        id: search
        Layout.fillWidth: true
        visible: Networking.wifiEnabled && panel.networks.length > 8
        placeholderText: "Filtrar redes"
        Accessible.name: placeholderText
    }

    Repeater {
        model: Networking.wifiEnabled ? panel.networks.filter(network => !search.visible
            || network.name.toLocaleLowerCase().includes(search.text.trim().toLocaleLowerCase())) : []

        RowLayout {
            id: row
            required property WifiNetwork modelData
            Layout.fillWidth: true

            PanelText {
                Layout.fillWidth: true
                text: row.modelData.name + " · " + Math.round(row.modelData.signalStrength * 100) + "%"
                    + (row.modelData.connected ? " · Conectada"
                        : row.modelData.known ? " · Salva"
                        : panel.supportsOpen(row.modelData) ? " · Aberta" : "")
                elide: Text.ElideRight
            }
            StatusButton {
                enabled: !row.modelData.stateChanging && !panel.pendingNetwork
                text: row.modelData.connected ? "Desconectar" : "Conectar"
                onClicked: panel.selectNetwork(row.modelData)
            }
            StatusButton {
                visible: row.modelData.known && panel.supportsPassword(row.modelData) && !row.modelData.connected
                enabled: !panel.pendingNetwork
                text: "󰌆"
                hint: "Trocar senha de " + row.modelData.name
                onClicked: panel.showPassword(row.modelData)
            }
            StatusButton {
                visible: row.modelData.known
                enabled: !row.modelData.stateChanging && !panel.pendingNetwork
                text: panel.forgetNetwork === row.modelData ? "Confirmar" : "×"
                hint: "Esquecer " + row.modelData.name
                onClicked: {
                    if (panel.forgetNetwork === row.modelData) {
                        row.modelData.forget();
                        panel.forgetNetwork = null;
                    } else {
                        panel.forgetNetwork = row.modelData;
                    }
                }
            }
        }
    }

    PanelText {
        visible: Networking.backend !== NetworkBackendType.NetworkManager
        text: "NetworkManager indisponível"
        color: Theme.muted
    }

    StatusButton {
        visible: Networking.backend === NetworkBackendType.NetworkManager
        text: "Editar perfis e redes ocultas"
        onClicked: Desktop.app(["nm-connection-editor"])
    }
}
