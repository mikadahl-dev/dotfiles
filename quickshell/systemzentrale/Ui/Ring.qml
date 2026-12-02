import QtQuick
import QtQuick.Shapes
import "root:/Config"

// Ringdiagramm fuer einen Prozentwert - genutzt fuer CPU, RAM und Datentraeger.
Item {
    id: root

    property real value: 0             // 0 – 100
    property real warnAt: 80
    property real criticalAt: 95
    property bool available: true
    property int thickness: 9
    property string centerText: ""
    property string captionText: ""
    property color ringColor: available ? Theme.levelColor(value, warnAt, criticalAt) : Theme.inactive

    implicitWidth: 128
    implicitHeight: 128

    readonly property real clamped: Math.max(0, Math.min(100, available ? value : 0))
    readonly property real radius: Math.min(width, height) / 2 - thickness / 2

    // Animierter Zwischenwert, damit der Bogen weich nachlaeuft.
    property real displayValue: 0
    Behavior on displayValue {
        NumberAnimation { duration: Theme.duration; easing.type: Theme.easing }
    }
    onClampedChanged: displayValue = clamped
    Component.onCompleted: displayValue = clamped

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        layer.enabled: true
        layer.samples: 4

        // Hintergrundring
        ShapePath {
            strokeColor: Theme.surfaceSunken
            strokeWidth: root.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.radius
                radiusY: root.radius
                startAngle: -90
                sweepAngle: 360
            }
        }

        // Wertring
        ShapePath {
            strokeColor: root.ringColor
            strokeWidth: root.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.radius
                radiusY: root.radius
                startAngle: -90
                sweepAngle: 360 * root.displayValue / 100
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 0

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.available ? root.centerText : "–"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTitle
            font.weight: Font.Light
            color: root.available ? Theme.text : Theme.textFaint
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.captionText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            color: Theme.textMuted
            visible: root.captionText.length > 0
        }
    }
}
