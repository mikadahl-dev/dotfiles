import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Ui/Cards"

// Systembereich: dieselben Messwerte wie in der Uebersicht, ergaenzt um das
// Ergebnis der Hardwareerkennung.
GridLayout {
    columns: 3
    rowSpacing: Theme.spacing
    columnSpacing: Theme.spacing

    CpuCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

    MemoryCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

    DiskCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

    SystemCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

    HardwareCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.columnSpan: 2
    }
}
