import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Ui/Cards"

GridLayout {
    columns: 3
    rowSpacing: Theme.spacing
    columnSpacing: Theme.spacing

    ClockCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.columnSpan: 2
    }

    SunCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

    WeatherCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.columnSpan: 3
    }
}
