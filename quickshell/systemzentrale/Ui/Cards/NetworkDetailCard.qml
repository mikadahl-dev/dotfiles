import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

// Ergaenzende Verbindungsdaten fuer den Netzwerkbereich.
Card {
    id: root

    readonly property var network: Backend.network
    readonly property var probe: (Backend.config.network || ({}))

    title: "Verbindungsdetails"
    icon: Icons.network
    statusText: network.type === "wifi" ? "WLAN"
              : (network.type === "ethernet" ? "Kabel"
              : (network.type === "vpn" ? "Tunnel" : "keine"))
    statusColor: network.connected ? Theme.info : Theme.inactive

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingTiny

        StatLine {
            label: "Schnittstelle"
            value: Format.orDash(root.network.interface)
        }

        StatLine {
            label: "IP-Adresse"
            value: Format.orDash(root.network.address)
        }

        StatLine {
            label: "SSID"
            value: Format.orDash(root.network.ssid)
            visible: root.network.type === "wifi"
        }

        StatLine {
            label: "Signal"
            value: root.network.signal !== undefined && root.network.signal !== null
                   ? root.network.signal + " %" + (root.network.signalDbm ? " / " + root.network.signalDbm + " dBm" : "")
                   : "–"
            visible: root.network.type === "wifi" && Backend.has("wifi")
        }

        StatLine {
            label: "Verbindungsgeschwindigkeit"
            value: root.network.linkSpeed ? root.network.linkSpeed + " Mbit/s" : "–"
            visible: root.network.type === "ethernet" && root.network.linkSpeed
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            Layout.bottomMargin: Theme.spacingSmall
            height: 1
            color: Theme.border
        }

        StatLine {
            label: "Internet erreichbar"
            value: root.network.online ? "ja" : "nein"
            valueColor: root.network.online ? Theme.ok : Theme.critical
        }

        StatLine {
            icon: Icons.latency
            label: "Latenz zu " + (root.probe.probe_host || "1.1.1.1")
            value: root.network.latency !== undefined && root.network.latency !== null
                   ? root.network.latency.toFixed(0) + " ms" : "–"
        }

        StatLine {
            icon: Icons.vpn
            label: "VPN"
            value: root.network.vpn ? "verbunden" : "getrennt"
            valueColor: root.network.vpn ? Theme.info : Theme.textMuted
            visible: Backend.has("network_manager")
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            Layout.bottomMargin: Theme.spacingSmall
            height: 1
            color: Theme.border
        }

        StatLine {
            icon: Icons.download
            label: "Uebertragen seit Systemstart"
            value: Format.bytes(root.network.totalDownload) + " / " + Format.bytes(root.network.totalUpload)
        }

        Sparkline {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            Layout.preferredHeight: 40
            values: Backend.uploadHistory
            lineColor: Theme.info
            autoScale: true
        }

        Text {
            text: "Upload-Verlauf der letzten 90 Sekunden"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            color: Theme.textFaint
        }
    }
}
