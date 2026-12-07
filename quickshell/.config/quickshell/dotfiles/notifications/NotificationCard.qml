import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import ".."

Rectangle {
    id: card

    required property var entry
    property int groupCount: 1
    property bool inHistory: false
    readonly property Notification notification: Notifications.lookup(entry.key)
    readonly property string imageUrl: {
        if (notification?.image)
            return notification.image;
        if (!entry.icon)
            return "";
        if (entry.icon.startsWith("/"))
            return "file://" + entry.icon;
        return Quickshell.iconPath(entry.icon, true);
    }

    implicitHeight: body.implicitHeight + 18
    color: Theme.surface
    border.color: entry.urgent ? Theme.danger : Theme.accent
    radius: 6

    ColumnLayout {
        id: body
        anchors { fill: parent; margins: 9 }
        spacing: 3

        RowLayout {
            Layout.fillWidth: true
            Image {
                source: card.imageUrl
                visible: status === Image.Ready
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                sourceSize.width: 48
                sourceSize.height: 48
                fillMode: Image.PreserveAspectFit
            }
            PanelText {
                Layout.fillWidth: true
                color: Theme.accent
                elide: Text.ElideRight
                text: card.entry.app + (card.groupCount > 1 ? " ×" + card.groupCount : "")
            }
            PanelText {
                visible: card.inHistory
                color: Theme.muted
                text: Qt.formatDateTime(new Date(card.entry.date), "dd/MM HH:mm")
            }
            StatusButton {
                text: "×"
                hint: card.inHistory ? "Remover do histórico" : "Dispensar"
                onClicked: card.inHistory ? Notifications.remove(card.entry.key) : Notifications.dismiss(card.entry.key)
            }
        }
        PanelText {
            Layout.fillWidth: true
            visible: text.length > 0
            text: card.entry.summary ?? ""
            font.bold: true
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
        PanelText {
            Layout.fillWidth: true
            visible: text.length > 0
            text: card.entry.body ?? ""
            wrapMode: Text.Wrap
            maximumLineCount: 5
            elide: Text.ElideRight
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4

            Repeater {
                model: card.notification?.actions ?? []
                StatusButton {
                    required property NotificationAction modelData
                    text: modelData.text || "Abrir"
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
