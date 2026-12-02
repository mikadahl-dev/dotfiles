pragma Singleton

import QtQuick
import Quickshell

//
// Sichtbarkeit, Bereichswechsel und Detailansichten.
//
// Ein Ort fuer den gesamten Navigationszustand, damit Esc, die Zifferntasten
// und die IPC-Kommandos dieselbe Logik benutzen.
//
Singleton {
    id: root

    property bool shown: false
    property int section: 0
    property string detail: ""

    // Ein Bereich wird ausgeblendet, sobald keine seiner Karten unterstuetzt
    // wird. "enabled" prueft genau das. Das Symbol steht als Name hier und wird
    // erst in der Navigationsleiste aufgeloest - Services bleibt so frei von
    // Darstellungsdetails.
    readonly property var sections: [
        { id: "overview",    title: "Uebersicht", enabled: true },
        { id: "system",      title: "System",     enabled: true },
        { id: "network",     title: "Netzwerk",   enabled: Backend.has("network") },
        { id: "power",       title: "Energie",    enabled: Backend.has("battery") || Backend.has("ac_adapter") },
        { id: "environment", title: "Umgebung",   enabled: Backend.has("environment") }
    ]

    readonly property var visibleSections: sections.filter(entry => entry.enabled)
    readonly property string currentSection: {
        const list = visibleSections;
        return list.length > 0 ? list[Math.min(section, list.length - 1)].id : "overview";
    }

    signal opened()
    signal closed()
    signal sectionChanged()

    function show() {
        if (shown)
            return;
        detail = "";
        shown = true;
        // setVisible(true) loest im Backend bereits eine volle Messrunde aus -
        // ein zusaetzliches refresh() wuerde die Delta-Grundlage der Verlaufs-
        // werte wieder verwerfen.
        Backend.setVisible(true);
        opened();
    }

    function hide() {
        if (!shown)
            return;
        shown = false;
        detail = "";
        Backend.setVisible(false);
        Navigation.reset();
        closed();
    }

    function toggle() {
        shown ? hide() : show();
    }

    function selectSection(index) {
        const list = visibleSections;
        if (index < 0 || index >= list.length)
            return;
        if (section === index && detail === "")
            return;
        detail = "";
        section = index;
        sectionChanged();
    }

    function selectSectionById(id) {
        const index = visibleSections.findIndex(entry => entry.id === id);
        if (index >= 0)
            selectSection(index);
    }

    function nextSection(step) {
        const list = visibleSections;
        if (list.length === 0)
            return;
        selectSection((section + step + list.length) % list.length);
    }

    function openDetail(id) {
        if (!id)
            return;
        detail = id;
    }

    function closeDetail() {
        detail = "";
    }

    // Esc: erst die Detailansicht, danach das Overlay.
    function back() {
        if (detail !== "") {
            closeDetail();
            return;
        }
        hide();
    }
}
