import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

Card {
    id: root

    readonly property var cpu: Backend.cpu
    readonly property real usage: cpu.usage !== undefined ? cpu.usage : 0
    readonly property var temperature: cpu.temperature

    title: "Prozessor"
    icon: Icons.cpu
    detailId: "cpu"
    statusText: Theme.levelName(usage, Theme.threshold("cpu_load_warn", 80), 95)
    statusColor: Theme.levelColor(usage, Theme.threshold("cpu_load_warn", 80), 95)

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacing

        Ring {
            Layout.preferredWidth: 116
            Layout.preferredHeight: 116
            value: root.usage
            warnAt: Theme.threshold("cpu_load_warn", 80)
            criticalAt: 95
            centerText: Math.round(root.usage) + "%"
            captionText: "Auslastung"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingTiny

            Text {
                text: root.cpu.model || "–"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSmall
                color: Theme.textMuted
                Layout.fillWidth: true
                elide: Text.ElideRight
            }

            // Temperatur nur zeigen, wenn ein Sensor gefunden wurde.
            StatLine {
                icon: Icons.temperature
                label: "Temperatur"
                value: Format.temperature(root.temperature)
                valueColor: Theme.levelColor(root.temperature,
                                             Theme.threshold("cpu_temp_warn", 80),
                                             Theme.threshold("cpu_temp_crit", 92))
                visible: Backend.has("cpu_temperature")
            }

            StatLine {
                label: "Takt"
                value: Format.frequency(root.cpu.frequency)
                visible: Backend.has("cpu_frequency")
            }

            StatLine {
                label: "Kerne"
                value: (root.cpu.physicalCores || "–") + " / " + (root.cpu.coreCount || "–") + " Threads"
            }

            StatLine {
                label: "Last (1/5/15)"
                value: {
                    const load = root.cpu.loadAverage;
                    return load ? load.map(v => v.toFixed(2)).join("  ") : "–";
                }
            }

            Sparkline {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                values: Backend.cpuHistory
                lineColor: Theme.levelColor(root.usage, Theme.threshold("cpu_load_warn", 80), 95)
                maximum: 100
            }
        }
    }
}
