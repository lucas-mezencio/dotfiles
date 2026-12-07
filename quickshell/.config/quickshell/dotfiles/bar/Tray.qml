import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import ".."

Row {
    visible: SystemTray.items.values.length > 0
    spacing: 4

    Repeater {
        model: SystemTray.items

        Item {
            id: entry

            required property SystemTrayItem modelData
            width: 20
            height: BarLayout.height

            Image {
                anchors.centerIn: parent
                width: 16
                height: 16
                fillMode: Image.PreserveAspectFit
                source: entry.modelData.icon
            }

            QsMenuAnchor {
                id: menu
                menu: entry.modelData.menu
                anchor.item: entry
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton || entry.modelData.onlyMenu) {
                        if (entry.modelData.hasMenu)
                            menu.open();
                    } else if (mouse.button === Qt.MiddleButton) {
                        entry.modelData.secondaryActivate();
                    } else {
                        entry.modelData.activate();
                    }
                }
                onWheel: wheel => entry.modelData.scroll(
                    wheel.angleDelta.y || wheel.angleDelta.x, !wheel.angleDelta.y)
            }
        }
    }
}
