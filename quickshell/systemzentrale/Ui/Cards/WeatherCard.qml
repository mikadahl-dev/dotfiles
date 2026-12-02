import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

// Stundenprognose und Kennwerte. Faellt sauber aus, wenn kein Standort oder
// keine Netzverbindung vorhanden ist.
Card {
    id: root

    readonly property var weather: Backend.weather
    readonly property bool hasWeather: weather.available === true
    readonly property var forecast: weather.forecast || []

    title: "Wetter"
    icon: Icons.weather(weather.symbol, weather.isDay)
    detailId: "weather"
    statusText: !hasWeather ? "nicht verfuegbar" : (weather.stale ? "veraltet" : "aktuell")
    statusColor: !hasWeather ? Theme.inactive : (weather.stale ? Theme.warn : Theme.ok)

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingSmall

        Text {
            text: root.hasWeather
                  ? root.weather.description + " in " + (root.weather.locationLabel || "–")
                  : (root.weather.reason || "Wetterdaten nicht verfuegbar")
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
            color: root.hasWeather ? Theme.text : Theme.textMuted
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Theme.spacingLarge
            rowSpacing: Theme.spacingTiny
            visible: root.hasWeather

            StatLine {
                label: "Temperatur"
                value: Format.orDash(root.weather.temperature, " °C")
            }
            StatLine {
                label: "Gefuehlt"
                value: Format.orDash(root.weather.apparentTemperature, " °C")
            }
            StatLine {
                icon: Icons.rain
                label: "Regen heute"
                value: Format.orDash(root.weather.precipitationProbability, " %")
            }
            StatLine {
                icon: Icons.humidity
                label: "Luftfeuchte"
                value: Format.orDash(root.weather.humidity, " %")
            }
            StatLine {
                icon: Icons.wind
                label: "Wind"
                value: Format.orDash(root.weather.windSpeed, " km/h")
                    + " " + Format.compass(root.weather.windDirection)
            }
            StatLine {
                label: "Hoch / Tief"
                value: Format.orDash(root.weather.high, "°") + " / " + Format.orDash(root.weather.low, "°")
            }
        }

        // Kleine Stundenprognose
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacingSmall
            spacing: Theme.spacingSmall
            visible: root.hasWeather && root.forecast.length > 0

            Repeater {
                model: root.forecast

                delegate: ColumnLayout {
                    required property var modelData

                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: modelData.time ? modelData.time.substring(11, 16) : "–"
                        font.family: Theme.fontFamilyMono
                        font.pixelSize: Theme.fontTiny
                        color: Theme.textFaint
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: Icons.weather(modelData.symbol, true)
                        font.family: Theme.iconFamily
                        font.pixelSize: Theme.fontLarge
                        color: Theme.accent
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: modelData.temperature !== null && modelData.temperature !== undefined
                              ? Math.round(modelData.temperature) + "°" : "–"
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSmall
                        color: Theme.text
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: Format.orDash(modelData.precipitationProbability, "%")
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontTiny
                        color: Theme.info
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }
        }
    }
}
