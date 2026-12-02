import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui/Cards"

//
// Hauptseite nach dem Layout aus Abschnitt 7 des Konzepts:
// Netzwerk | Zeit und Wetter (doppelt breit) | Akku, darunter die
// Systemmesswerte. Bewusst ohne Detailtiefe - alles Weitere liegt in den
// Detailansichten hinter Enter.
//
GridLayout {
    id: root

    columns: 4
    rowSpacing: Theme.spacing
    columnSpacing: Theme.spacing

    NetworkCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

    ClockCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.columnSpan: 2
    }

    BatteryCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
    }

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
}
