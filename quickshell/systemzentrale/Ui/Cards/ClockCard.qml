import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

//
// Uhrzeit, Datum, Standort, Wetter und Restzeit bis Sonnenuntergang.
//
// Die Uhr laeuft lokal im Frontend; das Backend liefert nur Sonnenzeiten und
// Wetter. So bleibt die Anzeige sekundengenau, ohne dass ein Prozess im
// Sekundentakt Daten schicken muss.
//
Card {
    id: root

    readonly property var environment: Backend.environment
    readonly property var sun: environment.sun || ({})
    readonly property var place: environment.location
    readonly property var weather: Backend.weather
    readonly property bool hasWeather: weather.available === true

    property date now: new Date()

    title: "Zeit und Umgebung"
    icon: Icons.clock
    detailId: "environment"
    statusText: {
        switch (root.sun.phase) {
        case "day":          return "Tag";
        case "twilight":     return "Daemmerung";
        case "night":        return "Nacht";
        case "polar_day":    return "Polartag";
        case "polar_night":  return "Polarnacht";
        default:             return "";
        }
    }
    statusColor: {
        switch (root.sun.phase) {
        case "day":       return Theme.warn;
        case "twilight":  return Theme.info;
        case "night":     return Theme.inactive;
        default:          return Theme.inactive;
        }
    }

    Timer {
        interval: 1000
        running: Router.shown
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingSmall

        Text {
            text: Format.clock(root.now)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontClock
            font.weight: Font.Thin
            color: Theme.text
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            text: Format.dateLong(root.now)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
            color: Theme.textMuted
            Layout.alignment: Qt.AlignHCenter
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            Layout.bottomMargin: Theme.spacingSmall
            height: 1
            color: Theme.border
        }

        // Standort und Wetter
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing
            visible: root.environment.hasLocation === true

            Text {
                text: Icons.weather(root.weather.symbol, root.weather.isDay)
                font.family: Theme.iconFamily
                font.pixelSize: 40
                color: Theme.accent
                visible: root.hasWeather
            }

            ColumnLayout {
                spacing: 0
                Layout.fillWidth: true

                Text {
                    text: {
                        if (!root.hasWeather)
                            return "–";
                        const temp = root.weather.temperature;
                        return (temp !== undefined && temp !== null ? Math.round(temp) : "–")
                             + " " + (root.weather.temperatureUnit || "°C");
                    }
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.Light
                    color: Theme.text
                }

                Text {
                    text: {
                        const label = root.place ? root.place.label : "Standort unbekannt";
                        return root.hasWeather ? label + " · " + root.weather.description : label;
                    }
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSmall
                    color: Theme.textMuted
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
            }

            ColumnLayout {
                spacing: 0
                visible: root.hasWeather

                Text {
                    text: "gefuehlt " + (root.weather.apparentTemperature !== undefined
                          && root.weather.apparentTemperature !== null
                          ? Math.round(root.weather.apparentTemperature) + " °C" : "–")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: Theme.textMuted
                    Layout.alignment: Qt.AlignRight
                }

                Text {
                    text: Icons.rain + " " + Format.orDash(root.weather.precipitationProbability, " %")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: Theme.textMuted
                    Layout.alignment: Qt.AlignRight
                }
            }
        }

        // Zeit bis Sonnenuntergang - im Konzept als Dauerinformation gefordert.
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            spacing: Theme.spacing
            visible: root.sun.sunset !== undefined && root.sun.sunset !== null

            Text {
                text: root.sun.isDaylight ? Icons.sunset : Icons.sunrise
                font.family: Theme.iconFamily
                font.pixelSize: Theme.fontLarge
                color: Theme.warn
            }

            ColumnLayout {
                spacing: 0
                Layout.fillWidth: true

                Text {
                    text: {
                        if (root.sun.isDaylight)
                            return "Noch " + Format.duration(root.remainingToSunset) + " bis Sonnenuntergang";
                        return "Sonnenaufgang in " + Format.duration(root.remainingToSunrise);
                    }
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSmall
                    color: Theme.text
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: Icons.sunrise + " " + Format.isoToClock(root.sun.sunrise)
                        + "   " + Icons.sunset + " " + Format.isoToClock(root.sun.sunset)
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: Theme.textFaint
                }
            }
        }

        Text {
            text: "Kein Standort ermittelt – Modus in config.json pruefen."
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            color: Theme.warn
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            visible: root.environment.hasLocation === false
        }
    }

    // Sekundengenaue Restzeiten: Backend-Zeitstempel minus lokale Uhr.
    readonly property int remainingToSunset: {
        const target = Format.isoToDate(root.sun.nextSunset);
        return target ? Math.max(0, Math.round((target.getTime() - root.now.getTime()) / 1000)) : 0;
    }

    readonly property int remainingToSunrise: {
        const target = Format.isoToDate(root.sun.nextSunrise);
        return target ? Math.max(0, Math.round((target.getTime() - root.now.getTime()) / 1000)) : 0;
    }
}
