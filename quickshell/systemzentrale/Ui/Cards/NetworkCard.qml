import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

Card {
    id: root

    readonly property var network: Backend.network
    readonly property bool connected: network.connected === true
    readonly property bool online: network.online === true
    readonly property bool isWifi: network.type === "wifi"

    title: "Netzwerk"
    icon: connected ? (isWifi ? Icons.signalLevel(network.signal) : Icons.ethernet) : Icons.offline
    detailId: "network"
    statusText: !connected ? "getrennt" : (online ? "online" : "kein Internet")
    statusColor: !connected ? Theme.critical : (online ? Theme.ok : Theme.warn)

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingSmall

        // Verbindungsname: SSID bei WLAN, sonst der Interfacename.
        Text {
            text: {
                if (!root.connected)
                    return "Keine Verbindung";
                if (root.isWifi)
                    return root.network.ssid || "WLAN";
                return root.network.interface || "Kabel";
            }
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLarge
            color: Theme.text
            Layout.fillWidth: true
            elide: Text.ElideRight
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingLarge

            ColumnLayout {
                spacing: 0
                Text {
                    text: Icons.download + "  " + Format.rate(root.network.download)
                    font.family: Theme.fontFamilyMono
                    font.pixelSize: Theme.fontBody
                    color: Theme.ok
                }
                Text {
                    text: "Download"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: Theme.textFaint
                }
            }

            ColumnLayout {
                spacing: 0
                Text {
                    text: Icons.upload + "  " + Format.rate(root.network.upload)
                    font.family: Theme.fontFamilyMono
                    font.pixelSize: Theme.fontBody
                    color: Theme.info
                }
                Text {
                    text: "Upload"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: Theme.textFaint
                }
            }

            Item { Layout.fillWidth: true }
        }

        Sparkline {
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            values: Backend.downloadHistory
            lineColor: Theme.ok
            autoScale: true
        }

        // Signalstaerke nur bei WLAN-Hardware.
        MeterBar {
            Layout.fillWidth: true
            visible: root.isWifi && Backend.has("wifi")
            label: "Signal"
            value: root.network.signal || 0
            valueText: root.network.signal !== undefined && root.network.signal !== null
                       ? root.network.signal + " %" + (root.network.signalDbm ? "  (" + root.network.signalDbm + " dBm)" : "")
                       : "–"
            // Bei Signal ist niedrig schlecht - deshalb umgekehrte Faerbung.
            barColor: root.network.signal >= 60 ? Theme.ok
                    : (root.network.signal >= 30 ? Theme.warn : Theme.critical)
        }

        StatLine {
            label: "IP-Adresse"
            value: Format.orDash(root.network.address)
        }

        StatLine {
            icon: Icons.latency
            label: "Latenz"
            value: root.network.latency !== undefined && root.network.latency !== null
                   ? root.network.latency.toFixed(0) + " ms" : "–"
            valueColor: root.online ? Theme.text : Theme.warn
        }

        StatLine {
            icon: Icons.vpn
            label: "VPN"
            value: "aktiv"
            valueColor: Theme.info
            visible: root.network.vpn === true
        }
    }
}
