import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

// Energiekennwerte und Kuehlung. Zeigt nur, was der jeweilige Treiber liefert.
Card {
    id: root

    readonly property var battery: Backend.battery
    readonly property var system: Backend.system
    readonly property var fans: system.fans || []

    title: "Energie und Kuehlung"
    icon: Icons.power
    statusText: battery.onAC ? "Netzbetrieb" : "Akkubetrieb"
    statusColor: battery.onAC ? Theme.ok : Theme.info

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingTiny

        StatLine {
            label: "Energieprofil"
            value: Format.orDash(root.battery.profile)
            valueColor: Theme.info
            visible: Backend.has("power_profiles")
        }

        StatLine {
            label: "Verfuegbare Profile"
            value: (root.battery.profiles || []).join(", ") || "–"
            mono: false
            visible: Backend.has("power_profiles")
        }

        StatLine {
            label: root.battery.charging ? "Ladeleistung" : "Leistungsaufnahme"
            value: Format.watts(root.battery.power)
            visible: Backend.has("battery_power_draw")
        }

        StatLine {
            label: "Energieinhalt"
            value: Format.orDash(root.battery.energyNow, " Wh") + " / "
                 + Format.orDash(root.battery.energyFull, " Wh")
            visible: root.battery.present === true && root.battery.energyFull
        }

        StatLine {
            label: "Ladegrenze"
            value: root.battery.chargeLimit ? root.battery.chargeLimit + " %" : "–"
            visible: Backend.has("charge_limit")
        }

        Text {
            text: "Ladegrenze wird noch nicht gesetzt – der Schalter folgt, sobald "
                + "die Steuerung ohne erhoehte Rechte moeglich ist."
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            color: Theme.textFaint
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            visible: Backend.has("charge_limit")
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            Layout.bottomMargin: Theme.spacingSmall
            height: 1
            color: Theme.border
            visible: root.fans.length > 0
        }

        Repeater {
            model: root.fans

            delegate: StatLine {
                required property var modelData
                icon: Icons.fan
                label: modelData.name + " (" + modelData.chip + ")"
                value: modelData.rpm + " rpm"
            }
        }

        Text {
            text: "Keine Luefterdrehzahlen verfuegbar."
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            color: Theme.textFaint
            visible: root.fans.length === 0
        }
    }
}
