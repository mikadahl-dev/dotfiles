pragma Singleton

import QtQuick
import Quickshell

// Einheitliche Formatierung aller Zahlen, Groessen und Zeiten.
Singleton {
    id: root

    readonly property var weekdays: ["Sonntag", "Montag", "Dienstag", "Mittwoch",
                                     "Donnerstag", "Freitag", "Samstag"]
    readonly property var months: ["Januar", "Februar", "Maerz", "April", "Mai", "Juni",
                                   "Juli", "August", "September", "Oktober", "November", "Dezember"]

    function bytes(value, digits) {
        if (value === undefined || value === null)
            return "–";
        const units = ["B", "KB", "MB", "GB", "TB", "PB"];
        let size = Math.abs(value);
        let index = 0;
        while (size >= 1024 && index < units.length - 1) {
            size /= 1024;
            index += 1;
        }
        const decimals = digits !== undefined ? digits : (index >= 3 ? 1 : (size < 10 && index > 0 ? 1 : 0));
        return size.toFixed(decimals) + " " + units[index];
    }

    // Durchsatz in Bytes/s, wie in Netzwerkkarten ueblich.
    function rate(value) {
        if (value === undefined || value === null)
            return "–";
        return bytes(value, undefined) + "/s";
    }

    function percent(value, digits) {
        if (value === undefined || value === null)
            return "–";
        return value.toFixed(digits !== undefined ? digits : 0) + " %";
    }

    function temperature(value) {
        if (value === undefined || value === null)
            return "–";
        return Math.round(value) + " °C";
    }

    function watts(value) {
        if (value === undefined || value === null)
            return "–";
        return value.toFixed(1) + " W";
    }

    function frequency(mhz) {
        if (mhz === undefined || mhz === null)
            return "–";
        return mhz >= 1000 ? (mhz / 1000).toFixed(2) + " GHz" : Math.round(mhz) + " MHz";
    }

    // Kompakte Dauer: 4 h 12 min / 12 min / 45 s
    function duration(seconds) {
        if (seconds === undefined || seconds === null || seconds < 0)
            return "–";
        const total = Math.floor(seconds);
        const days = Math.floor(total / 86400);
        const hours = Math.floor((total % 86400) / 3600);
        const minutes = Math.floor((total % 3600) / 60);

        if (days > 0)
            return days + " d " + hours + " h";
        if (hours > 0)
            return hours + " h " + minutes + " min";
        if (minutes > 0)
            return minutes + " min";
        return total + " s";
    }

    // Laengere Form fuer Uptime-Angaben.
    function uptime(seconds) {
        if (seconds === undefined || seconds === null)
            return "–";
        const total = Math.floor(seconds);
        const days = Math.floor(total / 86400);
        const hours = Math.floor((total % 86400) / 3600);
        const minutes = Math.floor((total % 3600) / 60);
        const parts = [];
        if (days > 0)
            parts.push(days + (days === 1 ? " Tag" : " Tage"));
        if (hours > 0)
            parts.push(hours + " h");
        parts.push(minutes + " min");
        return parts.join(" ");
    }

    function pad(value) {
        return value < 10 ? "0" + value : "" + value;
    }

    function clock(date) {
        return pad(date.getHours()) + ":" + pad(date.getMinutes());
    }

    function clockSeconds(date) {
        return clock(date) + ":" + pad(date.getSeconds());
    }

    function dateLong(date) {
        return weekdays[date.getDay()] + ", " + date.getDate() + ". "
             + months[date.getMonth()] + " " + date.getFullYear();
    }

    // ISO-Zeitstempel des Backends in eine lokale Uhrzeit uebersetzen.
    function isoToClock(iso) {
        if (!iso)
            return "–";
        const parsed = new Date(iso);
        return isNaN(parsed.getTime()) ? "–" : clock(parsed);
    }

    function isoToDate(iso) {
        if (!iso)
            return null;
        const parsed = new Date(iso);
        return isNaN(parsed.getTime()) ? null : parsed;
    }

    function compass(degrees) {
        if (degrees === undefined || degrees === null)
            return "–";
        const names = ["N", "NO", "O", "SO", "S", "SW", "W", "NW"];
        return names[Math.round(degrees / 45) % 8];
    }

    function orDash(value, suffix) {
        if (value === undefined || value === null || value === "")
            return "–";
        return "" + value + (suffix || "");
    }
}
