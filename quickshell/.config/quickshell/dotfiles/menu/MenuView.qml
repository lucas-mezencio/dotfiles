pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import ".."
import "Catalog.js" as Catalog

FocusScope {
    id: view

    required property var catalog
    signal dismissed()
    signal invoked(var item)
    property string route: "root"
    property var pending: null
    readonly property string heading: pending ? "Confirmar ação" :
        (catalog.find(row => row.id === route)?.label || "Menu")
    readonly property var rows: pending ? [
        {id: "cancel", label: "Cancelar", icon: "󰜺"},
        {id: "confirm", label: pending.label, icon: pending.icon, detail: "Confirmar"}
    ] : Catalog.filter(catalog.filter(row => search.text.trim()
        ? route === "root" || row.id.startsWith(route + ".")
        : row.parent === route), search.text)
    readonly property int desiredHeight: 112 + Math.max(1, Math.min(9, rows.length)) * 38

    function open(target: string): void {
        pending = null;
        route = target || "root";
        resetSearch();
    }

    function resetSearch(): void {
        search.clear();
        list.currentIndex = 0;
        list.positionViewAtBeginning();
        search.forceActiveFocus();
    }

    function back(): void {
        if (pending) {
            pending = null;
            resetSearch();
        } else if (search.text.length) {
            resetSearch();
        } else if (route !== "root") {
            const child = route;
            route = Catalog.parentId(route);
            resetSearch();
            const found = rows.findIndex(row => row.id === child);
            if (found >= 0) {
                list.currentIndex = found;
                list.positionViewAtIndex(found, ListView.Contain);
            }
        } else {
            dismissed();
        }
    }

    function activate(index: int): void {
        const row = rows[index];
        if (!row)
            return;
        if (pending) {
            if (row.id === "confirm")
                invoked(pending);
            else
                back();
        } else if (row.group) {
            open(row.id);
        } else if (row.confirm) {
            pending = row;
            resetSearch();
        } else {
            invoked(row);
        }
    }

    function move(delta: int): void {
        if (!rows.length)
            return;
        list.currentIndex = (list.currentIndex + delta + rows.length) % rows.length;
        list.positionViewAtIndex(list.currentIndex, ListView.Contain);
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.background
        border.color: Theme.accent
    }

    Item {
        id: header
        height: 34
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }

        StatusButton {
            id: backButton
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: view.route !== "root" || !!view.pending
            focusPolicy: Qt.NoFocus
            text: "‹"
            hint: "Voltar"
            onClicked: view.back()
        }

        PanelText {
            anchors.left: backButton.visible ? backButton.right : parent.left
            anchors.leftMargin: backButton.visible ? 7 : 6
            anchors.right: closeButton.left
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: view.heading
            color: Theme.accent
            font.pixelSize: 15
            font.bold: true
        }

        StatusButton {
            id: closeButton
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            focusPolicy: Qt.NoFocus
            text: "×"
            hint: "Fechar menu"
            onClicked: view.dismissed()
        }
    }

    TextField {
        id: search
        objectName: "desktopMenuSearch"
        anchors { top: header.bottom; left: header.left; right: header.right }
        height: 36
        selectByMouse: true
        focus: true
        Accessible.name: "Buscar no menu"
        placeholderText: view.pending ? "Escolha uma opção" : "Buscar…"
        readOnly: !!view.pending
        font.family: Theme.fontFamily
        font.pixelSize: 13
        color: Theme.text
        placeholderTextColor: Theme.muted
        selectionColor: Theme.accent
        selectedTextColor: Theme.background
        leftPadding: 12
        background: Rectangle {
            radius: 5
            color: Theme.surface
        }

        onTextChanged: {
            list.currentIndex = 0;
            list.positionViewAtBeginning();
        }
        Keys.priority: Keys.BeforeItem
        Keys.onPressed: event => {
            const ctrl = !!(event.modifiers & Qt.ControlModifier);
            if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J))
                view.move(1);
            else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K))
                view.move(-1);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                view.activate(list.currentIndex);
            else if (event.key === Qt.Key_Escape || (event.key === Qt.Key_Backspace && !text.length))
                view.back();
            else
                return;
            event.accepted = true;
        }
    }

    ListView {
        id: list
        objectName: "desktopMenuResults"
        anchors { top: search.bottom; left: search.left; right: search.right; bottom: parent.bottom; topMargin: 6; bottomMargin: 10 }
        clip: true
        model: view.rows
        currentIndex: 0
        boundsBehavior: Flickable.StopAtBounds
        onCountChanged: {
            if (count && (currentIndex < 0 || currentIndex >= count))
                currentIndex = 0;
        }
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        delegate: ItemDelegate {
            id: button
            required property int index
            required property var modelData
            width: ListView.view.width - 8
            height: 38
            focusPolicy: Qt.NoFocus
            hoverEnabled: true
            highlighted: ListView.isCurrentItem
            Accessible.name: modelData.label
            onClicked: view.activate(index)
            background: Rectangle {
                radius: 5
                color: button.highlighted || button.hovered ? Theme.surface : "transparent"
            }

            contentItem: Item {
                Image {
                    id: appIcon
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    width: 21
                    height: 21
                    sourceSize: Qt.size(width, height)
                    fillMode: Image.PreserveAspectFit
                    visible: !!button.modelData.appIcon
                    source: !visible ? "" : button.modelData.appIcon.startsWith("/")
                        ? "file://" + button.modelData.appIcon
                        : Quickshell.iconPath(button.modelData.appIcon, "application-x-executable")
                }
                PanelText {
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    width: appIcon.width
                    visible: !appIcon.visible
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.accent
                    font.pixelSize: 15
                    text: button.modelData.icon || "󰀻"
                }
                PanelText {
                    id: detail
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: implicitWidth < parent.width * 0.4 ? implicitWidth : parent.width * 0.4
                    elide: Text.ElideRight
                    font.pixelSize: 11
                    color: Theme.muted
                    text: button.modelData.group ? "›" : (search.text || view.pending ? button.modelData.detail || "" : "")
                }
                PanelText {
                    anchors { left: appIcon.right; right: detail.left; verticalCenter: parent.verticalCenter; leftMargin: 10; rightMargin: 10 }
                    text: button.modelData.label
                    elide: Text.ElideRight
                }
            }
        }
    }

    PanelText {
        anchors.centerIn: list
        visible: !list.count
        color: Theme.muted
        text: search.text ? "Nenhum resultado" : "Nenhuma opção disponível"
    }
}
