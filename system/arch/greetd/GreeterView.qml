import QtQuick
import QtQuick.Controls

Item {
    id: view

    required property GreeterAuth auth
    required property bool interactive
    property string brand: "Arch Linux"
    property url logo: ""

    Item {
        id: branding
        width: Math.min(parent.width * 0.84, 680)
        height: Math.max(48, Math.min(130, parent.height * 0.2))
        anchors.centerIn: parent
        anchors.verticalCenterOffset: view.interactive ? -Math.min(30, parent.height * 0.07) : 0

        Image {
            id: image
            anchors.fill: parent
            source: view.logo
            fillMode: Image.PreserveAspectFit
            visible: status === Image.Ready
        }

        Text {
            anchors.centerIn: parent
            visible: !image.visible
            text: view.brand
            textFormat: Text.PlainText
            color: "#7aa2f7"
            font.pixelSize: Math.max(30, Math.min(96, branding.height * 0.83, branding.width * 0.12))
            font.weight: Font.DemiBold
        }
    }

    Column {
        anchors.top: branding.bottom
        anchors.topMargin: Math.min(32, view.height * 0.05)
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(320, Math.max(0, view.width - 40))
        spacing: 10
        visible: view.interactive

        TextField {
            id: response
            width: parent.width
            height: 46
            enabled: view.interactive && view.auth.available && view.auth.account !== ""
                && (!view.auth.active || view.auth.waiting)
            focus: enabled
            echoMode: view.auth.waiting && view.auth.echo ? TextInput.Normal : TextInput.Password
            color: "#c0caf5"
            placeholderTextColor: "#a9b1d6"
            placeholderText: view.auth.waiting ? view.auth.prompt : "Senha de " + view.auth.account
            Accessible.name: placeholderText
            inputMethodHints: echoMode === TextInput.Normal ? Qt.ImhNone
                : Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
            padding: 12

            background: Rectangle {
                color: "#1f2335"
                border.color: response.activeFocus ? "#7aa2f7" : "#565f89"
            }

            onEnabledChanged: {
                if (enabled)
                    forceActiveFocus();
                else
                    clear();
            }
            onAccepted: {
                const value = text;
                clear();
                view.auth.submit(value);
            }
        }

        Text {
            width: parent.width
            text: !view.auth.available ? "Conexão com greetd indisponível." : view.auth.status ||
                (view.auth.active && !view.auth.waiting ? "Autenticando…" : "")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            color: view.auth.active ? "#a9b1d6" : "#f7768e"
            visible: text.length > 0
        }
    }
}
