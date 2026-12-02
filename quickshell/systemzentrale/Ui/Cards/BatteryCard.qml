import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

Card {
    id: root

    readonly property var battery: Backend.battery
    readonly property bool present: battery.present === true
    readonly property int percent: battery.percent !== undefined ? battery.percent : 0
    readonly property bool charging: battery.charging === true

    // Die ganze Karte entfaellt auf Geraeten ohne Akku und ohne Netzteilsensor.
    visible: Backend.has("battery") || Backend.has("ac_adapter")

    title: present ? "Akku" : "Stromversorgung"
    icon: Icons.battery(percent, charging)
    detailId: "battery"
    statusText: {
        if (!present)
            return battery.onAC ? "Netzbetrieb" : "unbekannt";
        if (battery.critical)
            return "kritisch";
        if (battery.low)
            return "niedrig";
        if (charging)
            return "laedt";
        if (battery.full)
            return "voll";
        return "entlaedt";
    }
    statusColor: {
        if (!present)
            return Theme.info;
        if (battery.critical)
            return Theme.critical;
        if (battery.low)
            return Theme.warn;
        return charging || battery.full ? Theme.ok : Theme.info;
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingSmall

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing
            visible: root.present

            Text {
                text: root.percent + " %"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontDisplay
                font.weight: Font.Light
                color: root.battery.critical ? Theme.critical
                     : (root.battery.low ? Theme.warn : Theme.text)
            }

            ColumnLayout {
                spacing: 0
                Layout.fillWidth: true

                // TTE beim Entladen, TTF beim Laden - nur eine Zahl auf einmal.
                Text {
                    text: {
                        if (root.battery.timeToEmpty)
                            return Format.duration(root.battery.timeToEmpty) + " Laufzeit";
                        if (root.battery.timeToFull)
                            return Format.duration(root.battery.timeToFull) + " bis voll";
                        if (root.battery.full)
                            return "vollstaendig geladen";
                        return "Restzeit wird berechnet";
                    }
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSmall
                    color: Theme.textMuted
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: root.battery.onAC ? Icons.plug + "  Netzteil angeschlossen" : "Akkubetrieb"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: Theme.textFaint
                    visible: Backend.has("ac_adapter")
                }
            }
        }

        MeterBar {
            Layout.fillWidth: true
            visible: root.present
            label: "Ladestand"
            value: root.percent
            valueText: root.percent + " %"
            // Beim Akku ist ein niedriger Wert das Problem.
            barColor: root.battery.critical ? Theme.critical
                    : (root.battery.low ? Theme.warn : Theme.ok)
        }

        // Leistungsaufnahme nur, wenn der Treiber power_now/current_now liefert.
        StatLine {
            label: root.charging ? "Ladeleistung" : "Leistungsaufnahme"
            value: Format.watts(root.battery.power)
            visible: Backend.has("battery_power_draw") && root.battery.power !== null
        }

        StatLine {
            label: "Akkuzustand"
            value: root.battery.health !== undefined && root.battery.health !== null
                   ? root.battery.health.toFixed(0) + " % der Nennkapazitaet" : "–"
            valueColor: root.battery.health >= 80 ? Theme.ok
                      : (root.battery.health >= 60 ? Theme.warn : Theme.critical)
            visible: Backend.has("battery_health")
        }

        StatLine {
            label: "Ladegrenze"
            value: root.battery.chargeLimit ? root.battery.chargeLimit + " %" : "–"
            visible: Backend.has("charge_limit") && root.battery.chargeLimit
        }

        // Energieprofil nur mit power-profiles-daemon.
        StatLine {
            label: "Energieprofil"
            value: Format.orDash(root.battery.profile)
            valueColor: Theme.info
            visible: Backend.has("power_profiles")
        }

        Text {
            text: "Kein Akku erkannt – Geraet laeuft am Netz."
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            color: Theme.textMuted
            visible: !root.present
        }
    }
}
