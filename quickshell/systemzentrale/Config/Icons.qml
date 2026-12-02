pragma Singleton

import QtQuick
import Quickshell

// Nerd-Font-Glyphen an einer Stelle. Wer eine andere Schrift nutzt, tauscht
// hier die Zeichen und muss die Oberflaeche nicht anfassen.
Singleton {
    id: root

    // Bereiche
    readonly property string overview: ""
    readonly property string system: ""
    readonly property string network: ""
    readonly property string power: ""
    readonly property string environment: ""

    // Messwerte
    readonly property string cpu: ""
    readonly property string memory: ""
    readonly property string disk: ""
    readonly property string temperature: ""
    readonly property string fan: ""
    readonly property string clock: ""
    readonly property string uptime: ""
    readonly property string host: ""

    // Netzwerk
    readonly property string wifi: ""
    readonly property string ethernet: ""
    readonly property string vpn: ""
    readonly property string offline: ""
    readonly property string download: ""
    readonly property string upload: ""
    readonly property string latency: ""

    // Energie
    readonly property string batteryFull: ""
    readonly property string batteryThreeQuarter: ""
    readonly property string batteryHalf: ""
    readonly property string batteryQuarter: ""
    readonly property string batteryEmpty: ""
    readonly property string charging: ""
    readonly property string plug: ""

    // Umgebung
    readonly property string sunrise: ""
    readonly property string sunset: ""
    readonly property string location: ""
    readonly property string wind: ""
    readonly property string humidity: ""
    readonly property string rain: ""

    // Status
    readonly property string ok: ""
    readonly property string warn: ""
    readonly property string error: ""
    readonly property string unavailable: ""
    readonly property string chevron: ""

    // Akkusymbol passend zum Ladestand.
    function battery(percent, charging) {
        if (charging)
            return root.charging;
        if (percent === undefined || percent === null)
            return batteryEmpty;
        if (percent >= 90) return batteryFull;
        if (percent >= 65) return batteryThreeQuarter;
        if (percent >= 40) return batteryHalf;
        if (percent >= 15) return batteryQuarter;
        return batteryEmpty;
    }

    // Wettersymbole nach dem symbol-Feld des Backends.
    function weather(symbol, isDay) {
        switch (symbol) {
        case "clear":            return isDay ? "" : "";
        case "mostly-clear":     return isDay ? "" : "";
        case "partly-cloudy":    return isDay ? "" : "";
        case "overcast":         return "";
        case "fog":              return "";
        case "drizzle":          return "";
        case "freezing-drizzle": return "";
        case "rain":             return "";
        case "freezing-rain":    return "";
        case "snow":             return "";
        case "snow-showers":     return "";
        case "showers":          return "";
        case "thunderstorm":     return "";
        case "thunderstorm-hail":return "";
        default:                 return "";
        }
    }

    // Signalstaerke als vierstufige Balkenanzeige.
    function signalLevel(percent) {
        if (percent === undefined || percent === null)
            return offline;
        if (percent >= 75) return "";
        if (percent >= 50) return "";
        if (percent >= 25) return "";
        return "";
    }
}
