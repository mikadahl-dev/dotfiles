import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

Card {
    id: root

    readonly property var system: Backend.system

    title: "System"
    icon: Icons.host
    detailId: "system"
    statusText: Backend.ready ? "verbunden" : "getrennt"
    statusColor: Backend.ready ? Theme.ok : Theme.critical

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingTiny

        StatLine {
            icon: Icons.host
            label: "Hostname"
            value: Format.orDash(root.system.hostname)
        }

        StatLine {
            label: "Distribution"
            value: Format.orDash(root.system.distribution)
            mono: false
        }

        StatLine {
            label: "Kernel"
            value: Format.orDash(root.system.kernel)
        }

        StatLine {
            icon: Icons.uptime
            label: "Laufzeit"
            value: Format.uptime(root.system.uptime)
        }

        StatLine {
            label: "Prozesse"
            value: Format.orDash(root.system.processes)
        }

        // Luefterdrehzahlen nur, wenn hwmon sie meldet.
        StatLine {
            icon: Icons.fan
            label: "Luefter"
            value: {
                const fans = root.system.fans || [];
                if (fans.length === 0)
                    return "–";
                return Math.max(...fans.map(fan => fan.rpm)) + " rpm";
            }
            visible: Backend.has("fan_sensors") && (root.system.fans || []).length > 0
        }
    }
}
