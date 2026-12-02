import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"

// Senkrechte Bereichsleiste. Zeigt nur Bereiche, die auf dieser Maschine
// ueberhaupt Inhalt haben, und beschriftet die Zifferntasten.
Rectangle {
    id: root

    implicitWidth: 210
    color: Theme.surfaceSunken
    radius: Theme.radiusLarge
    border.width: Theme.borderWidth
    border.color: Theme.border

    function iconFor(id) {
        switch (id) {
        case "overview":    return Icons.overview;
        case "system":      return Icons.system;
        case "network":     return Icons.network;
        case "power":       return Icons.power;
        case "environment": return Icons.environment;
        default:            return "";
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacing
        spacing: Theme.spacingSmall

        Text {
            text: "Systemzentrale"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1.0
            color: Theme.textFaint
            Layout.bottomMargin: Theme.spacingSmall
        }

        Repeater {
            model: Router.visibleSections

            delegate: Rectangle {
                required property var modelData
                required property int index

                Layout.fillWidth: true
                implicitHeight: 44
                radius: Theme.radiusSmall

                readonly property bool active: Router.section === index

                color: active ? Theme.withAlpha(Theme.accent, 0.16)
                              : (hover.hovered ? Theme.surfaceRaised : "transparent")
                border.width: active ? Theme.borderWidth : 0
                border.color: Theme.withAlpha(Theme.accent, 0.45)

                Behavior on color {
                    ColorAnimation { duration: Theme.durationFast }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.spacing
                    anchors.rightMargin: Theme.spacing
                    spacing: Theme.spacingSmall

                    Text {
                        text: root.iconFor(modelData.id)
                        font.family: Theme.iconFamily
                        font.pixelSize: Theme.fontLarge
                        color: active ? Theme.accent : Theme.textMuted
                    }

                    Text {
                        text: modelData.title
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontBody
                        color: active ? Theme.text : Theme.textMuted
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }

                    // Kurztaste sichtbar machen - "1–5" aus dem Bedienkonzept.
                    Text {
                        text: index + 1
                        font.family: Theme.fontFamilyMono
                        font.pixelSize: Theme.fontTiny
                        color: Theme.textFaint
                    }
                }

                HoverHandler {
                    id: hover
                }

                TapHandler {
                    onTapped: Router.selectSection(index)
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }

        // Statuszeile der Backend-Verbindung.
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: Backend.ready ? Theme.ok : Theme.critical
            }

            Text {
                text: Backend.ready ? "Backend " + Backend.version : "Backend getrennt"
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontTiny
                color: Theme.textFaint
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
        }
    }
}
