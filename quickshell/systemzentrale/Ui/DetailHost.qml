import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"

//
// Zeigt die zu Router.detail passende Detailansicht.
//
// Die Detailansichten beantworten die Fragen, die auf der Hauptseite bewusst
// weggelassen wurden: einzelne Kerne, alle Laufwerke, vollstaendige
// Netzwerkdaten.
//
Item {
    id: root

    readonly property string detailId: Router.detail

    // Abgedunkelter Hintergrund; ein Klick daneben schliesst die Ansicht.
    Rectangle {
        anchors.fill: parent
        color: Theme.withAlpha(Theme.backdrop, 0.55)

        TapHandler {
            onTapped: Router.closeDetail()
        }
    }

    Loader {
        anchors.centerIn: parent
        width: Math.min(root.width - Theme.spacingHuge * 2, 980)
        height: Math.min(root.height - Theme.spacingHuge * 2, 720)

        sourceComponent: {
            switch (root.detailId) {
            case "cpu":         return cpuDetail;
            case "memory":      return memoryDetail;
            case "disk":        return diskDetail;
            case "network":     return networkDetail;
            case "battery":     return batteryDetail;
            case "system":      return systemDetail;
            case "hardware":    return hardwareDetail;
            case "environment": // Umgebung und Wetter teilen sich eine Ansicht
            case "weather":     return weatherDetail;
            default:            return null;
            }
        }
    }

    // --- CPU: alle Kerne -----------------------------------------------------

    Component {
        id: cpuDetail

        DetailSheet {
            id: cpuSheet

            readonly property var cpu: Backend.cpu

            title: "Prozessor"
            subtitle: cpu.model || ""
            icon: Icons.cpu

            GridLayout {
                Layout.fillWidth: true
                columns: 4
                columnSpacing: Theme.spacingLarge
                rowSpacing: Theme.spacingTiny

                StatLine {
                    label: "Auslastung"
                    value: Format.percent(cpuSheet.cpu.usage, 1)
                }
                StatLine {
                    label: "Temperatur"
                    value: Format.temperature(cpuSheet.cpu.temperature)
                    visible: Backend.has("cpu_temperature")
                }
                StatLine {
                    label: "Takt"
                    value: Format.frequency(cpuSheet.cpu.frequency)
                    visible: Backend.has("cpu_frequency")
                }
                StatLine {
                    label: "Governor"
                    value: Format.orDash(cpuSheet.cpu.governor)
                }
            }

            Sparkline {
                Layout.fillWidth: true
                Layout.preferredHeight: 80
                values: Backend.cpuHistory
                lineColor: Theme.accent
                maximum: 100
            }

            Text {
                text: "Kerne einzeln"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
                color: Theme.textMuted
                Layout.topMargin: Theme.spacing
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 4
                columnSpacing: Theme.spacingLarge
                rowSpacing: Theme.spacingSmall

                Repeater {
                    model: cpuSheet.cpu.cores || []

                    delegate: MeterBar {
                        required property var modelData

                        Layout.fillWidth: true
                        label: "Kern " + modelData.id
                        value: modelData.usage
                        valueText: Math.round(modelData.usage) + " %"
                        warnAt: 80
                        criticalAt: 95
                    }
                }
            }
        }
    }

    // --- Arbeitsspeicher -----------------------------------------------------

    Component {
        id: memoryDetail

        DetailSheet {
            id: memorySheet

            readonly property var memory: Backend.memory

            title: "Arbeitsspeicher"
            subtitle: Format.bytes(memory.total) + " insgesamt"
            icon: Icons.memory

            MeterBar {
                Layout.fillWidth: true
                label: "Belegt"
                value: memorySheet.memory.usage || 0
                valueText: Format.bytes(memorySheet.memory.used)
                warnAt: Theme.threshold("memory_warn", 85)
                criticalAt: Theme.threshold("memory_crit", 95)
            }

            MeterBar {
                Layout.fillWidth: true
                label: "Swap"
                value: memorySheet.memory.swapUsage || 0
                valueText: Format.bytes(memorySheet.memory.swapUsed)
                visible: memorySheet.memory.hasSwap === true
                warnAt: 50
                criticalAt: 80
            }

            StatLine { label: "Verfuegbar"; value: Format.bytes(memorySheet.memory.available) }
            StatLine { label: "Cache"; value: Format.bytes(memorySheet.memory.cached) }
            StatLine { label: "Puffer"; value: Format.bytes(memorySheet.memory.buffers) }
            StatLine { label: "Swap gesamt"; value: Format.bytes(memorySheet.memory.swapTotal) }
        }
    }

    // --- Laufwerke -----------------------------------------------------------

    Component {
        id: diskDetail

        DetailSheet {
            id: diskSheet

            readonly property var disk: Backend.disk

            title: "Datentraeger"
            subtitle: (disk.volumes || []).length + " eingehaengte Laufwerke"
            icon: Icons.disk

            Repeater {
                model: diskSheet.disk.volumes || []

                delegate: Rectangle {
                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: volumeColumn.implicitHeight + Theme.spacing * 2
                    color: Theme.surfaceSunken
                    radius: Theme.radiusSmall
                    border.width: Theme.borderWidth
                    border.color: Theme.border

                    ColumnLayout {
                        id: volumeColumn
                        anchors.fill: parent
                        anchors.margins: Theme.spacing
                        spacing: Theme.spacingTiny

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: modelData.mountpoint
                                font.family: Theme.fontFamilyMono
                                font.pixelSize: Theme.fontBody
                                color: Theme.text
                                Layout.fillWidth: true
                                elide: Text.ElideMiddle
                            }

                            Text {
                                text: modelData.device + "  ·  " + modelData.filesystem
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontTiny
                                color: Theme.textFaint
                            }
                        }

                        MeterBar {
                            Layout.fillWidth: true
                            label: Format.bytes(modelData.used) + " belegt"
                            value: modelData.usage
                            valueText: Format.bytes(modelData.free) + " frei"
                            warnAt: Theme.threshold("disk_warn", 85)
                            criticalAt: Theme.threshold("disk_crit", 95)
                        }
                    }
                }
            }
        }
    }

    // --- Netzwerk ------------------------------------------------------------

    Component {
        id: networkDetail

        DetailSheet {
            id: networkSheet

            readonly property var network: Backend.network
            readonly property bool isWifi: network.type === "wifi"

            title: "Netzwerk"
            subtitle: network.interface || "keine Verbindung"
            icon: Icons.network

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spacingHuge
                rowSpacing: Theme.spacingTiny

                StatLine { label: "Verbindungstyp"; value: Format.orDash(networkSheet.network.type) }
                StatLine { label: "Schnittstelle"; value: Format.orDash(networkSheet.network.interface) }
                StatLine { label: "IP-Adresse"; value: Format.orDash(networkSheet.network.address) }
                StatLine {
                    label: "SSID"
                    value: Format.orDash(networkSheet.network.ssid)
                    visible: networkSheet.isWifi
                }
                StatLine {
                    label: "Signal"
                    value: Format.orDash(networkSheet.network.signal, " %")
                    visible: networkSheet.isWifi
                }
                StatLine {
                    label: "Pegel"
                    value: Format.orDash(networkSheet.network.signalDbm, " dBm")
                    visible: networkSheet.isWifi
                }
                StatLine {
                    label: "Internet"
                    value: networkSheet.network.online ? "erreichbar" : "nicht erreichbar"
                    valueColor: networkSheet.network.online ? Theme.ok : Theme.critical
                }
                StatLine { label: "Latenz"; value: Format.orDash(networkSheet.network.latency, " ms") }
                StatLine { label: "Download"; value: Format.rate(networkSheet.network.download) }
                StatLine { label: "Upload"; value: Format.rate(networkSheet.network.upload) }
                StatLine { label: "Summe empfangen"; value: Format.bytes(networkSheet.network.totalDownload) }
                StatLine { label: "Summe gesendet"; value: Format.bytes(networkSheet.network.totalUpload) }
            }

            Sparkline {
                Layout.fillWidth: true
                Layout.preferredHeight: 90
                values: Backend.downloadHistory
                lineColor: Theme.ok
                autoScale: true
            }
        }
    }

    // --- Akku ----------------------------------------------------------------

    Component {
        id: batteryDetail

        DetailSheet {
            id: batterySheet

            readonly property var battery: Backend.battery

            title: battery.present ? "Akku " + (battery.name || "") : "Stromversorgung"
            subtitle: battery.onAC ? "Netzteil angeschlossen" : "Akkubetrieb"
            icon: Icons.battery(battery.percent, battery.charging)

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spacingHuge
                rowSpacing: Theme.spacingTiny

                StatLine { label: "Ladestand"; value: Format.orDash(batterySheet.battery.percent, " %") }
                StatLine { label: "Zustand"; value: Format.orDash(batterySheet.battery.status) }
                StatLine { label: "Verbleibende Laufzeit"; value: Format.duration(batterySheet.battery.timeToEmpty) }
                StatLine { label: "Verbleibende Ladezeit"; value: Format.duration(batterySheet.battery.timeToFull) }
                StatLine {
                    label: "Leistung"
                    value: Format.watts(batterySheet.battery.power)
                    visible: Backend.has("battery_power_draw")
                }
                StatLine {
                    label: "Akkuzustand"
                    value: Format.orDash(batterySheet.battery.health, " %")
                    visible: Backend.has("battery_health")
                }
                StatLine { label: "Energieinhalt"; value: Format.orDash(batterySheet.battery.energyNow, " Wh") }
                StatLine { label: "Nennkapazitaet"; value: Format.orDash(batterySheet.battery.energyFull, " Wh") }
                StatLine {
                    label: "Ladegrenze"
                    value: Format.orDash(batterySheet.battery.chargeLimit, " %")
                    visible: Backend.has("charge_limit")
                }
                StatLine {
                    label: "Energieprofil"
                    value: Format.orDash(batterySheet.battery.profile)
                    visible: Backend.has("power_profiles")
                }
            }
        }
    }

    // --- System --------------------------------------------------------------

    Component {
        id: systemDetail

        DetailSheet {
            id: systemSheet

            readonly property var system: Backend.system

            title: "System"
            subtitle: system.hostname || ""
            icon: Icons.host

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spacingHuge
                rowSpacing: Theme.spacingTiny

                StatLine { label: "Distribution"; value: Format.orDash(systemSheet.system.distribution); mono: false }
                StatLine { label: "Kernel"; value: Format.orDash(systemSheet.system.kernel) }
                StatLine { label: "Laufzeit"; value: Format.uptime(systemSheet.system.uptime); mono: false }
                StatLine { label: "Prozesse"; value: Format.orDash(systemSheet.system.processes) }
                StatLine {
                    label: "Backend"
                    value: Backend.ready ? "verbunden (" + Backend.version + ")" : "getrennt"
                    valueColor: Backend.ready ? Theme.ok : Theme.critical
                }
                StatLine { label: "Letzter Fehler"; value: Backend.lastError || "keiner"; mono: false }
            }

            Repeater {
                model: systemSheet.system.fans || []

                delegate: StatLine {
                    required property var modelData

                    icon: Icons.fan
                    label: modelData.name + " (" + modelData.chip + ")"
                    value: modelData.rpm + " rpm"
                }
            }
        }
    }

    // --- Hardwareerkennung ---------------------------------------------------

    Component {
        id: hardwareDetail

        DetailSheet {
            title: "Hardwareerkennung"
            subtitle: "Rohdaten der Capability-Pruefung"
            icon: Icons.system

            Text {
                text: JSON.stringify(Backend.capabilities, null, 2)
                font.family: Theme.fontFamilyMono
                font.pixelSize: Theme.fontTiny
                color: Theme.textMuted
                wrapMode: Text.NoWrap
                Layout.fillWidth: true
            }
        }
    }

    // --- Umgebung und Wetter -------------------------------------------------

    Component {
        id: weatherDetail

        DetailSheet {
            id: weatherSheet

            readonly property var weather: Backend.weather
            readonly property var environment: Backend.environment
            readonly property var sun: environment.sun || ({})

            title: "Umgebung"
            subtitle: environment.location ? environment.location.label : "Standort unbekannt"
            icon: Icons.environment

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spacingHuge
                rowSpacing: Theme.spacingTiny

                StatLine { label: "Sonnenaufgang"; value: Format.isoToClock(weatherSheet.sun.sunrise) }
                StatLine { label: "Sonnenuntergang"; value: Format.isoToClock(weatherSheet.sun.sunset) }
                StatLine { label: "Daemmerungsbeginn"; value: Format.isoToClock(weatherSheet.sun.dawn) }
                StatLine { label: "Daemmerungsende"; value: Format.isoToClock(weatherSheet.sun.dusk) }
                StatLine { label: "Tageslicht"; value: weatherSheet.sun.isDaylight ? "ja" : "nein" }
                StatLine { label: "Phase"; value: Format.orDash(weatherSheet.sun.phase) }
                StatLine { label: "Zeitzone"; value: Format.orDash(weatherSheet.environment.timezone) }
                StatLine {
                    label: "Standortquelle"
                    value: weatherSheet.environment.location
                           ? weatherSheet.environment.location.source : "–"
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Theme.border
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spacingHuge
                rowSpacing: Theme.spacingTiny
                visible: weatherSheet.weather.available === true

                StatLine { label: "Wetter"; value: Format.orDash(weatherSheet.weather.description); mono: false }
                StatLine { label: "Temperatur"; value: Format.orDash(weatherSheet.weather.temperature, " °C") }
                StatLine { label: "Gefuehlt"; value: Format.orDash(weatherSheet.weather.apparentTemperature, " °C") }
                StatLine { label: "Luftfeuchte"; value: Format.orDash(weatherSheet.weather.humidity, " %") }
                StatLine { label: "Regenwahrscheinlichkeit"; value: Format.orDash(weatherSheet.weather.precipitationProbability, " %") }
                StatLine { label: "Wind"; value: Format.orDash(weatherSheet.weather.windSpeed, " km/h") }
                StatLine { label: "Hoechstwert"; value: Format.orDash(weatherSheet.weather.high, " °C") }
                StatLine { label: "Tiefstwert"; value: Format.orDash(weatherSheet.weather.low, " °C") }
                StatLine { label: "Beobachtet"; value: Format.orDash(weatherSheet.weather.observedAt) }
                StatLine { label: "Datenstand"; value: weatherSheet.weather.stale ? "aus dem Cache" : "aktuell" }
            }

            Text {
                text: "Wetterdaten von Open-Meteo. Standort und Wetter lassen sich in "
                    + "~/.config/niri-systemzentrale/config.json fest vorgeben."
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontTiny
                color: Theme.textFaint
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
    }
}
