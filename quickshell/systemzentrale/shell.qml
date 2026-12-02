//@ pragma UseQApplication

import QtQuick
import Quickshell
import Quickshell.Io
import "root:/Services"
import "root:/Ui"

//
// Niri-Systemzentrale - Einstiegspunkt.
//
// Die Shell laeuft dauerhaft als systemd-User-Service. Das Overlay wird nicht
// gestartet und beendet, sondern per IPC ein- und ausgeblendet; dadurch ist es
// sofort da und das Backend kann seine Messreihen ueber die Zeit halten.
//
//   qs -c systemzentrale ipc call zentrale toggle
//   qs -c systemzentrale ipc call zentrale open
//   qs -c systemzentrale ipc call zentrale close
//   qs -c systemzentrale ipc call zentrale section netzwerk
//
ShellRoot {
    id: shell

    // Auf welchem Monitor das Overlay erscheint. Ohne Niri-IPC bleibt es der
    // erste Bildschirm.
    property var targetScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null

    Overlay {
        screen: shell.targetScreen
    }

    // --- Monitorauswahl ------------------------------------------------------

    // Niri kennt den fokussierten Output; danach richtet sich das Overlay, damit
    // es auf dem Bildschirm erscheint, an dem gerade gearbeitet wird.
    Process {
        id: focusedOutput

        command: ["niri", "msg", "--json", "focused-output"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const output = JSON.parse(text);
                    const screens = Quickshell.screens;
                    for (let index = 0; index < screens.length; index++) {
                        if (screens[index].name === output.name) {
                            shell.targetScreen = screens[index];
                            break;
                        }
                    }
                } catch (error) {
                    // Kein Niri oder unerwartete Ausgabe: erster Bildschirm bleibt.
                }
            }
        }
    }

    function showOverlay() {
        if (Backend.has("niri_ipc"))
            focusedOutput.running = true;
        Router.show();
    }

    // --- IPC -----------------------------------------------------------------

    IpcHandler {
        target: "zentrale"

        function toggle(): string {
            Router.shown ? Router.hide() : shell.showOverlay();
            return Router.shown ? "offen" : "geschlossen";
        }

        function open(): string {
            shell.showOverlay();
            return "offen";
        }

        function close(): string {
            Router.hide();
            return "geschlossen";
        }

        // Direkt in einen Bereich springen, z. B. fuer eigene Quickbinds.
        function section(name: string): string {
            shell.showOverlay();
            Router.selectSectionById(name.toLowerCase());
            return Router.currentSection;
        }

        // Detailansicht direkt oeffnen.
        function detail(name: string): string {
            shell.showOverlay();
            Router.openDetail(name.toLowerCase());
            return Router.detail;
        }

        function refresh(): string {
            Backend.refresh();
            return "aktualisiert";
        }

        // config.json neu einlesen, ohne den Dienst neu zu starten.
        function reload(): string {
            Backend.reloadConfig();
            return "Konfiguration neu geladen";
        }

        function status(): string {
            return JSON.stringify({
                shown: Router.shown,
                section: Router.currentSection,
                detail: Router.detail,
                backend: Backend.ready,
                version: Backend.version
            });
        }
    }

    // Beim Start ist das Overlay geschlossen; das Backend darf gleich in den
    // sparsamen Modus.
    Component.onCompleted: Backend.setVisible(false)
}
