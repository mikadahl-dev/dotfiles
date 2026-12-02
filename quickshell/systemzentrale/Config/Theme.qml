pragma Singleton

import QtQuick
import Quickshell
import "root:/Services"

//
// Zentrales Design-Token-System.
//
// Alle Farben, Abstaende und Schriftgroessen der Oberflaeche kommen von hier.
// Die Werte richten sich nach theme.mode aus config.json; das Backend schickt
// die Konfiguration beim Start und nach "reload".
//
Singleton {
    id: root

    readonly property var themeConfig: Backend.config.theme || ({})
    readonly property string mode: themeConfig.mode === "light" ? "light" : "dark"
    readonly property bool isDark: mode === "dark"
    readonly property color accent: themeConfig.accent || "#7aa2f7"
    readonly property bool animations: themeConfig.animations !== false

    // --- Flaechen ------------------------------------------------------------
    readonly property color backdrop: isDark ? "#05070c" : "#e7eaf0"
    readonly property real backdropOpacity: themeConfig.backdropOpacity !== undefined
        ? themeConfig.backdropOpacity : 0.72

    readonly property color surface: isDark ? "#11151f" : "#ffffff"
    readonly property color surfaceRaised: isDark ? "#171d2a" : "#f6f7fa"
    readonly property color surfaceSunken: isDark ? "#0b0f17" : "#eceff4"
    readonly property color overlayTint: isDark ? "#0d111a" : "#f2f4f8"

    // --- Linien --------------------------------------------------------------
    readonly property color border: isDark ? "#232b3d" : "#d4d9e3"
    readonly property color borderStrong: isDark ? "#33405a" : "#b8c0ce"
    readonly property color borderFocus: accent

    // --- Text ----------------------------------------------------------------
    readonly property color text: isDark ? "#e6ebf5" : "#141821"
    readonly property color textMuted: isDark ? "#96a0b8" : "#5a6377"
    readonly property color textFaint: isDark ? "#5c6680" : "#8c94a5"
    readonly property color textOnAccent: isDark ? "#05070c" : "#ffffff"

    // --- Status --------------------------------------------------------------
    // Farbe ist nie der einzige Traeger einer Bedeutung; jede Karte zeigt
    // zusaetzlich Text und Symbol.
    readonly property color ok: isDark ? "#7ee2a8" : "#1e8e4f"
    readonly property color warn: isDark ? "#f5c26b" : "#a86a00"
    readonly property color critical: isDark ? "#f58a8a" : "#c0392b"
    readonly property color inactive: isDark ? "#4b5468" : "#9aa2b1"
    readonly property color info: accent

    // --- Geometrie -----------------------------------------------------------
    readonly property int radius: themeConfig.cornerRadius !== undefined ? themeConfig.cornerRadius : 16
    readonly property int radiusSmall: Math.max(6, radius - 8)
    readonly property int radiusLarge: radius + 8

    readonly property int spacingTiny: 4
    readonly property int spacingSmall: 8
    readonly property int spacing: 14
    readonly property int spacingLarge: 22
    readonly property int spacingHuge: 34

    readonly property int cardPadding: 18
    readonly property int borderWidth: 1
    readonly property int focusWidth: 2

    // --- Typografie ----------------------------------------------------------
    readonly property string fontFamily: "Ubuntu Sans"
    readonly property string fontFamilyMono: "JetBrainsMono Nerd Font"
    readonly property string iconFamily: "JetBrainsMono Nerd Font"

    readonly property int fontTiny: 11
    readonly property int fontSmall: 13
    readonly property int fontBody: 15
    readonly property int fontLarge: 19
    readonly property int fontTitle: 25
    readonly property int fontDisplay: 44
    readonly property int fontClock: 92

    // --- Bewegung ------------------------------------------------------------
    readonly property int durationFast: animations ? 110 : 0
    readonly property int duration: animations ? 190 : 0
    readonly property int durationSlow: animations ? 320 : 0
    readonly property int easing: Easing.OutCubic

    // --- Helfer --------------------------------------------------------------

    // Schwellwerte kommen aus config.json, damit Anzeige und Warnungen
    // dieselbe Quelle nutzen wie das Backend.
    function threshold(name, fallback) {
        const thresholds = Backend.config.thresholds || ({});
        return thresholds[name] !== undefined ? thresholds[name] : fallback;
    }

    // Ampelfarbe fuer einen Messwert; ueber ist "hoeher ist schlechter".
    function levelColor(value, warnAt, criticalAt) {
        if (value === undefined || value === null)
            return inactive;
        if (value >= criticalAt)
            return critical;
        if (value >= warnAt)
            return warn;
        return ok;
    }

    function levelName(value, warnAt, criticalAt) {
        if (value === undefined || value === null)
            return "unbekannt";
        if (value >= criticalAt)
            return "kritisch";
        if (value >= warnAt)
            return "erhoeht";
        return "normal";
    }

    function withAlpha(base, alpha) {
        return Qt.rgba(base.r, base.g, base.b, alpha);
    }
}
