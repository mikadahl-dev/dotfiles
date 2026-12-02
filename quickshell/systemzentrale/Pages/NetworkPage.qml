import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Ui/Cards"

GridLayout {
    columns: 2
    rowSpacing: Theme.spacing
    columnSpacing: Theme.spacing

    NetworkCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

    NetworkDetailCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }
}
