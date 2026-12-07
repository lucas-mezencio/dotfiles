import QtQuick
import QtQuick.Layouts
import ".."

ColumnLayout {
    id: history
    property bool confirmClear: false

    Component.onCompleted: Notifications.unread = 0
    Connections {
        target: Notifications
        function onUnreadChanged(): void {
            if (Notifications.unread > 0)
                Notifications.unread = 0;
        }
    }

    RowLayout {
        Layout.fillWidth: true
        StatusButton {
            text: Notifications.dnd ? "Desativar Não Perturbe" : "Não Perturbe"
            highlighted: Notifications.dnd
            onClicked: Notifications.dnd = !Notifications.dnd
        }
        StatusButton {
            text: history.confirmClear ? "Confirmar limpeza" : "Limpar histórico"
            enabled: Notifications.history.length > 0
            onClicked: {
                if (history.confirmClear)
                    Notifications.clear();
                history.confirmClear = !history.confirmClear;
            }
        }
    }
    PanelText { text: "Histórico vazio"; visible: Notifications.history.length === 0 }
    Repeater {
        model: Notifications.history
        NotificationCard {
            required property var modelData
            Layout.fillWidth: true
            inHistory: true
            entry: modelData
        }
    }
}
