import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

// Sonnenstand, Tageslichtstatus und Restzeiten. Die Zeiten berechnet das
// Backend lokal - die Karte funktioniert daher auch ohne Netz.
Card {
    id: root

    readonly property var environment: Backend.environment
    readonly property var sun: environment.sun || ({})
    readonly property bool hasSun: sun.sunset !== undefined && sun.sunset !== null

    property date now: new Date()

    title: "Sonne und Tageslicht"
    icon: sun.isDaylight ? Icons.sunset : Icons.sunrise
    statusText: {
        switch (root.sun.phase) {
        case "day":         return "Tag";
        case "twilight":    return "Daemmerung";
        case "night":       return "Nacht";
        case "polar_day":   return "Polartag";
        case "polar_night": return "Polarnacht";
        default:            return "unbekannt";
        }
    }
    statusColor: root.sun.isDaylight ? Theme.warn : Theme.inactive

    Timer {
        interval: 1000
        running: Router.shown
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    readonly property int toSunset: {
        const target = Format.isoToDate(root.sun.nextSunset);
        return target ? Math.max(0, Math.round((target.getTime() - root.now.getTime()) / 1000)) : 0;
    }
    readonly property int toSunrise: {
        const target = Format.isoToDate(root.sun.nextSunrise);
        return target ? Math.max(0, Math.round((target.getTime() - root.now.getTime()) / 1000)) : 0;
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingSmall

        Text {
            text: root.sun.isDaylight
                  ? Format.duration(root.toSunset)
                  : Format.duration(root.toSunrise)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontDisplay
            font.weight: Font.Light
            color: Theme.text
            visible: root.hasSun
        }

        Text {
            text: root.sun.isDaylight ? "bis Sonnenuntergang" : "bis Sonnenaufgang"
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            color: Theme.textMuted
            visible: root.hasSun
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            height: 1
            color: Theme.border
            visible: root.hasSun
        }

        StatLine {
            icon: Icons.sunrise
            label: "Sonnenaufgang"
            value: Format.isoToClock(root.sun.sunrise)
        }

        StatLine {
            icon: Icons.sunset
            label: "Sonnenuntergang"
            value: Format.isoToClock(root.sun.sunset)
        }

        StatLine {
            label: "Daemmerungsbeginn"
            value: Format.isoToClock(root.sun.dawn)
        }

        StatLine {
            label: "Daemmerungsende"
            value: Format.isoToClock(root.sun.dusk)
        }

        StatLine {
            icon: Icons.location
            label: "Standort"
            value: root.environment.location ? root.environment.location.label : "unbekannt"
            mono: false
        }

        Text {
            text: root.environment.location
                  ? "Quelle: " + (root.environment.location.source === "geoip"
                      ? "IP-Geolokation" : "Konfiguration")
                  : ""
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            color: Theme.textFaint
            visible: text.length > 0
        }

        Text {
            text: "In dieser Breite geht die Sonne heute nicht auf bzw. unter."
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            color: Theme.textMuted
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            visible: !root.hasSun && root.environment.hasLocation === true
        }
    }
}
