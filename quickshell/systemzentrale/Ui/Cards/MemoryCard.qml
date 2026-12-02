import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

Card {
    id: root

    readonly property var memory: Backend.memory
    readonly property real usage: memory.usage !== undefined ? memory.usage : 0

    title: "Arbeitsspeicher"
    icon: Icons.memory
    detailId: "memory"
    statusText: Theme.levelName(usage,
                                Theme.threshold("memory_warn", 85),
                                Theme.threshold("memory_crit", 95))
    statusColor: Theme.levelColor(usage,
                                  Theme.threshold("memory_warn", 85),
                                  Theme.threshold("memory_crit", 95))

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacing

        Ring {
            Layout.preferredWidth: 116
            Layout.preferredHeight: 116
            value: root.usage
            warnAt: Theme.threshold("memory_warn", 85)
            criticalAt: Theme.threshold("memory_crit", 95)
            centerText: Math.round(root.usage) + "%"
            captionText: "belegt"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingTiny

            StatLine {
                label: "Belegt"
                value: Format.bytes(root.memory.used) + " / " + Format.bytes(root.memory.total)
            }

            StatLine {
                label: "Verfuegbar"
                value: Format.bytes(root.memory.available)
                valueColor: Theme.ok
            }

            StatLine {
                label: "Cache"
                value: Format.bytes(root.memory.cached)
            }

            // Swap-Zeile entfaellt auf Systemen ohne Auslagerungsdatei.
            MeterBar {
                Layout.fillWidth: true
                Layout.topMargin: Theme.spacingSmall
                visible: Backend.has("swap") && root.memory.hasSwap === true
                label: "Swap"
                value: root.memory.swapUsage || 0
                valueText: Format.bytes(root.memory.swapUsed) + " / " + Format.bytes(root.memory.swapTotal)
                warnAt: 50
                criticalAt: 80
            }

            Text {
                text: "Kein Swap konfiguriert"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontTiny
                color: Theme.textFaint
                visible: root.memory.hasSwap === false
            }
        }
    }
}
