import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"

// Detailansicht ueber dem Inhalt. Esc schliesst sie, ohne das Overlay zu beenden.
Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    property string icon: ""

    default property alias body: bodyColumn.data

    color: Theme.surface
    radius: Theme.radiusLarge
    border.width: Theme.borderWidth
    border.color: Theme.borderStrong

    // Faengt Klicks auf freie Flaechen ab. Muss als erstes Kind stehen, damit
    // die Bedienelemente darueber liegen - ohne das wuerde ein Klick ins Blatt
    // beim Hintergrund landen und die Detailansicht schliessen.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingLarge
        spacing: Theme.spacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing

            Text {
                text: root.icon
                font.family: Theme.iconFamily
                font.pixelSize: Theme.fontTitle
                color: Theme.accent
                visible: root.icon.length > 0
            }

            ColumnLayout {
                spacing: 0
                Layout.fillWidth: true

                Text {
                    text: root.title
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.Light
                    color: Theme.text
                }

                Text {
                    text: root.subtitle
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSmall
                    color: Theme.textMuted
                    visible: root.subtitle.length > 0
                }
            }

            Rectangle {
                implicitWidth: closeLabel.implicitWidth + Theme.spacing
                implicitHeight: 30
                radius: Theme.radiusSmall
                color: closeHover.hovered ? Theme.surfaceRaised : Theme.surfaceSunken
                border.width: Theme.borderWidth
                border.color: Theme.border

                Text {
                    id: closeLabel
                    anchors.centerIn: parent
                    text: "Esc  zurueck"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: Theme.textMuted
                }

                HoverHandler { id: closeHover }
                TapHandler { onTapped: Router.closeDetail() }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.border
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: bodyColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: bodyColumn
                width: parent.width
                spacing: Theme.spacing
            }
        }
    }
}
