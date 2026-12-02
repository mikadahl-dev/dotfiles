import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

Card {
    id: root

    readonly property var disk: Backend.disk
    readonly property var rootVolume: disk.root || ({})
    readonly property real usage: rootVolume.usage !== undefined ? rootVolume.usage : 0

    title: "Datentraeger"
    icon: Icons.disk
    detailId: "disk"
    statusText: Theme.levelName(usage,
                                Theme.threshold("disk_warn", 85),
                                Theme.threshold("disk_crit", 95))
    statusColor: Theme.levelColor(usage,
                                  Theme.threshold("disk_warn", 85),
                                  Theme.threshold("disk_crit", 95))

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacing

        Ring {
            Layout.preferredWidth: 116
            Layout.preferredHeight: 116
            value: root.usage
            warnAt: Theme.threshold("disk_warn", 85)
            criticalAt: Theme.threshold("disk_crit", 95)
            centerText: Math.round(root.usage) + "%"
            captionText: root.rootVolume.mountpoint || "/"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingTiny

            StatLine {
                label: "Belegt"
                value: Format.bytes(root.rootVolume.used) + " / " + Format.bytes(root.rootVolume.total)
            }

            StatLine {
                label: "Frei"
                value: Format.bytes(root.rootVolume.free)
                valueColor: Theme.ok
            }

            StatLine {
                label: "Dateisystem"
                value: Format.orDash(root.rootVolume.filesystem)
            }

            StatLine {
                label: "Lesen / Schreiben"
                value: Format.rate(root.disk.readBytes) + "  " + Format.rate(root.disk.writeBytes)
                visible: root.disk.readBytes !== undefined
            }

            Text {
                text: {
                    const count = (root.disk.volumes || []).length;
                    return count > 1 ? count + " Laufwerke – Details mit Enter" : "";
                }
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontTiny
                color: Theme.textFaint
                visible: text.length > 0
                Layout.topMargin: Theme.spacingTiny
            }
        }
    }
}
