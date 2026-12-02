import QtQuick
import "root:/Config"

// Kompakter Verlauf der letzten Messwerte. Skaliert entweder auf einen festen
// Maximalwert (z. B. 100 %) oder automatisch auf das Maximum der Reihe.
Canvas {
    id: root

    property var values: []
    property color lineColor: Theme.accent
    property real maximum: 100
    property bool autoScale: false
    property bool filled: true

    implicitHeight: 42

    onValuesChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const context = getContext("2d");
        context.reset();

        const data = values || [];
        if (data.length < 2)
            return;

        let peak = maximum;
        if (autoScale) {
            peak = 1;
            for (let index = 0; index < data.length; index++)
                peak = Math.max(peak, data[index]);
            peak *= 1.15;
        }

        const stepX = width / (data.length - 1);
        const pointY = value => height - Math.max(0, Math.min(1, value / peak)) * (height - 2) - 1;

        context.beginPath();
        context.moveTo(0, pointY(data[0]));
        for (let index = 1; index < data.length; index++)
            context.lineTo(index * stepX, pointY(data[index]));

        if (filled) {
            context.lineTo(width, height);
            context.lineTo(0, height);
            context.closePath();
            const gradient = context.createLinearGradient(0, 0, 0, height);
            gradient.addColorStop(0, Qt.rgba(lineColor.r, lineColor.g, lineColor.b, 0.35));
            gradient.addColorStop(1, Qt.rgba(lineColor.r, lineColor.g, lineColor.b, 0.0));
            context.fillStyle = gradient;
            context.fill();
        }

        context.beginPath();
        context.moveTo(0, pointY(data[0]));
        for (let index = 1; index < data.length; index++)
            context.lineTo(index * stepX, pointY(data[index]));
        context.strokeStyle = lineColor;
        context.lineWidth = 1.6;
        context.lineJoin = "round";
        context.stroke();
    }
}
