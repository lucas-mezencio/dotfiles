import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."

ColumnLayout {
    id: calendar
    property int viewMonth: Desktop.date.getMonth()
    property int viewYear: Desktop.date.getFullYear()

    function move(months: int): void {
        const date = new Date(viewYear, viewMonth + months, 1);
        viewMonth = date.getMonth();
        viewYear = date.getFullYear();
    }

    RowLayout {
        Layout.fillWidth: true
        StatusButton { text: "‹"; hint: "Mês anterior"; onClicked: calendar.move(-1) }
        PanelText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(new Date(calendar.viewYear, calendar.viewMonth, 1), "MMMM yyyy")
        }
        StatusButton { text: "›"; hint: "Próximo mês"; onClicked: calendar.move(1) }
    }

    DayOfWeekRow {
        Layout.fillWidth: true
        delegate: PanelText {
            required property string shortName
            text: shortName
            horizontalAlignment: Text.AlignHCenter
        }
    }
    MonthGrid {
        Layout.fillWidth: true
        month: calendar.viewMonth
        year: calendar.viewYear
        delegate: PanelText {
            required property var model
            text: model.day
            color: model.today ? Theme.accent : model.month === calendar.viewMonth ? Theme.text : Theme.muted
            font.bold: model.today
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }
}
