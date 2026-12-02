import QtQuick
import "root:/Config"

// Waagerechte Auslastungsanzeige mit Beschriftung und Ampelfarbe.
Item {
    id: root

    property string label: ""
    property string valueText: ""
    property real value: 0            // 0 – 100
    property real warnAt: 80
    property real criticalAt: 95
    property bool available: true
    property color barColor: available ? Theme.levelColor(value, warnAt, criticalAt) : Theme.inactive

    implicitHeight: labelRow.height + track.height + Theme.spacingTiny
    implicitWidth: 160

    Row {
        id: labelRow
        width: parent.width
        spacing: Theme.spacingSmall

        Text {
            text: root.label
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            color: Theme.textMuted
            width: parent.width - valueLabel.width - Theme.spacingSmall
            elide: Text.ElideRight
        }

        Text {
            id: valueLabel
            text: root.available ? root.valueText : "nicht verfuegbar"
            font.family: Theme.fontFamilyMono
            font.pixelSize: Theme.fontSmall
            color: root.available ? Theme.text : Theme.textFaint
        }
    }

    Rectangle {
        id: track
        anchors.top: labelRow.bottom
        anchors.topMargin: Theme.spacingTiny
        width: parent.width
        height: 6
        radius: 3
        color: Theme.surfaceSunken

        Rectangle {
            width: parent.width * Math.max(0, Math.min(100, root.available ? root.value : 0)) / 100
            height: parent.height
            radius: parent.radius
            color: root.barColor

            Behavior on width {
                NumberAnimation { duration: Theme.duration; easing.type: Theme.easing }
            }
            Behavior on color {
                ColorAnimation { duration: Theme.duration }
            }
        }
    }
}
