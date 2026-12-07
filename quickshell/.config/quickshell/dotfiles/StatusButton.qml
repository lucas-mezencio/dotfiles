import QtQuick
import QtQuick.Controls

Button {
    id: control

    property string hint: ""
    property color ink: highlighted ? Theme.accent : Theme.text

    implicitHeight: 24
    leftPadding: 6
    rightPadding: 6
    topPadding: 2
    bottomPadding: 2
    hoverEnabled: true
    font.family: Theme.fontFamily
    font.pixelSize: 12
    ToolTip.delay: 500
    ToolTip.visible: hovered && hint.length > 0
    ToolTip.text: hint
    Accessible.name: hint.length > 0 ? hint : text

    background: Rectangle {
        radius: 4
        color: control.down || control.hovered || control.highlighted ? Theme.surface : "transparent"
        border.color: control.activeFocus ? Theme.accent : "transparent"
    }

    contentItem: Text {
        text: control.text
        font: control.font
        color: control.ink
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
