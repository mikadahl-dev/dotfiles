pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

//
// Bindeglied zum Python-Backend.
//
// Das Backend laeuft als Kindprozess dieser Shell: NDJSON auf stdout, Kommandos
// auf stdin. Damit haengt sein Lebenszyklus am Overlay und es braucht weder
// Socket noch eigenen systemd-Unit.
//
Singleton {
    id: root

    // --- Zustand je Domain ---------------------------------------------------
    property var cpu: ({})
    property var memory: ({})
    property var disk: ({})
    property var network: ({})
    property var battery: ({})
    property var system: ({})
    property var environment: ({})
    property var weather: ({})

    property var capabilities: ({})
    property var config: ({})

    property bool ready: false
    property string version: ""
    property string lastError: ""
    property var domains: []

    // Kurze Verlaeufe fuer Sparklines. Bewusst im Frontend gehalten, damit das
    // Backend zustandslos bleibt.
    property var cpuHistory: []
    property var downloadHistory: []
    property var uploadHistory: []
    readonly property int historyLength: 60

    signal snapshot(string domain, var data)

    // --- Capability-Abfrage --------------------------------------------------

    // Einzige Stelle, an der die Oberflaeche entscheidet, ob eine Funktion
    // sichtbar ist. Unbekannte Namen gelten als nicht unterstuetzt.
    function has(name) {
        const value = capabilities[name];
        if (value === undefined)
            return false;
        if (typeof value === "object" && value !== null)
            return value.any === true;
        return value === true;
    }

    function detail(name) {
        const detail = capabilities._detail;
        return detail ? detail[name] : undefined;
    }

    // --- Kommandos -----------------------------------------------------------

    function send(command) {
        if (!process.running)
            return;
        process.write(JSON.stringify(command) + "\n");
    }

    // Gewuenschter Sparbetrieb. Wird beim "ready" erneut geschickt, falls die
    // Oberflaeche frueher umgeschaltet hat, als das Backend bereit war.
    property bool overlayVisible: false

    function setVisible(visible) {
        overlayVisible = visible;
        send({ cmd: "visible", value: visible });
    }

    function refresh(domain) {
        send(domain ? { cmd: "refresh", domain: domain } : { cmd: "refresh" });
    }

    function relocate() {
        send({ cmd: "relocate" });
    }

    function reloadConfig() {
        send({ cmd: "reload" });
    }

    // --- Prozess -------------------------------------------------------------

    function pushHistory(list, value) {
        const next = list.slice(list.length >= historyLength ? 1 : 0);
        next.push(value);
        return next;
    }

    // XDG_DATA_HOME respektieren, sonst der Standardpfad.
    readonly property string backendDir: (Quickshell.env("XDG_DATA_HOME")
        || (Quickshell.env("HOME") + "/.local/share")) + "/niri-systemzentrale/backend"

    Process {
        id: process

        // -u haelt stdout ungepuffert, sonst kaeme NDJSON blockweise an.
        command: ["python3", "-u", "-m", "szd"]
        workingDirectory: root.backendDir
        running: true
        stdinEnabled: true

        environment: ({
            // PYTHONPATH zusaetzlich zum Arbeitsverzeichnis: so findet der
            // Interpreter das Modul unabhaengig davon, aus welchem Verzeichnis
            // der Dienst gestartet wurde.
            PYTHONPATH: root.backendDir,
            PYTHONUNBUFFERED: "1",
            PYTHONDONTWRITEBYTECODE: "1"
        })

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => root.handleLine(line)
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                if (line.trim().length > 0)
                    console.warn("[systemzentrale-backend]", line);
            }
        }

        onExited: (code, status) => {
            root.ready = false;
            root.lastError = "Backend beendet (Code " + code + ")";
            console.warn("[systemzentrale] Backend beendet, Neustart in 3 s");
            restartTimer.start();
        }
    }

    Timer {
        id: restartTimer
        interval: 3000
        repeat: false
        onTriggered: process.running = true
    }

    function handleLine(line) {
        if (!line || line.length === 0)
            return;

        let message;
        try {
            message = JSON.parse(line);
        } catch (error) {
            console.warn("[systemzentrale] unlesbare Backend-Zeile:", line.substring(0, 120));
            return;
        }

        switch (message.type) {
        case "ready":
            ready = true;
            version = message.data.version || "";
            domains = message.data.domains || [];
            lastError = "";
            // Sichtbarkeit nachreichen: das Backend startet im vollen Takt.
            send({ cmd: "visible", value: overlayVisible });
            break;

        case "capabilities":
            capabilities = message.data;
            break;

        case "config":
            config = message.data;
            break;

        case "snapshot":
            applySnapshot(message.domain, message.data);
            break;

        case "error":
            lastError = (message.domain || "") + ": " + (message.data.message || "");
            break;
        }
    }

    function applySnapshot(domain, data) {
        switch (domain) {
        case "cpu":
            cpu = data;
            cpuHistory = pushHistory(cpuHistory, data.usage || 0);
            break;
        case "memory":
            memory = data;
            break;
        case "disk":
            disk = data;
            break;
        case "network":
            network = data;
            downloadHistory = pushHistory(downloadHistory, data.download || 0);
            uploadHistory = pushHistory(uploadHistory, data.upload || 0);
            break;
        case "battery":
            battery = data;
            break;
        case "system":
            system = data;
            break;
        case "environment":
            environment = data;
            break;
        case "weather":
            weather = data;
            break;
        }
        snapshot(domain, data);
    }
}
