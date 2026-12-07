pragma ComponentBehavior: Bound
import QtQuick
import ".."

Row {
    id: row

    required property var names
    required property var components
    spacing: BarLayout.spacing

    Repeater {
        model: row.names

        Loader {
            required property string modelData
            width: item?.visible ? Math.min(modelData === "activeWindow" ? 170 : Infinity, item.implicitWidth) : 0
            sourceComponent: row.components[modelData] ?? null
        }
    }
}
