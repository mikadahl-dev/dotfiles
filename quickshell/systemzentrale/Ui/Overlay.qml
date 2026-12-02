import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "root:/Config"
import "root:/Pages"
import "root:/Services"

//
// Das Fullscreen-Overlay.
//
// Layer-Shell auf der Overlay-Ebene mit exklusivem Tastaturfokus: die
// Systemzentrale liegt ueber allen Fenstern, bekommt jede Taste und jeden
// Klick und gibt beides beim Schliessen sofort wieder frei.
//
PanelWindow {
    id: window

    // Nur sichtbar heisst hier auch: Layer-Surface existiert. Solange das
    // Overlay verborgen ist, greift es keine Eingaben ab.
    visible: Router.shown

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "systemzentrale"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    // --- Hintergrund ---------------------------------------------------------

    Rectangle {
        anchors.fill: parent
        color: Theme.backdrop
        opacity: Router.shown ? Theme.backdropOpacity : 0

        Behavior on opacity {
            NumberAnimation { duration: Theme.duration; easing.type: Theme.easing }
        }

        // Klick neben den Inhalt schliesst das Overlay.
        TapHandler {
            onTapped: Router.hide()
        }
    }

    // --- Inhalt --------------------------------------------------------------

    FocusScope {
        id: keyboardScope

        anchors.fill: parent
        focus: true

        // Der Inhalt faengt Klicks ab, damit sie nicht am Hintergrund landen.
        MouseArea {
            anchors.fill: frame
            acceptedButtons: Qt.AllButtons
            onPressed: mouse => mouse.accepted = true
        }

        Item {
            id: frame

            anchors.centerIn: parent
            width: Math.min(parent.width - Theme.spacingHuge * 2, 1680)
            height: Math.min(parent.height - Theme.spacingHuge * 2, 1000)

            opacity: Router.shown ? 1 : 0
            scale: Router.shown ? 1 : 0.98

            Behavior on opacity {
                NumberAnimation { duration: Theme.duration; easing.type: Theme.easing }
            }
            Behavior on scale {
                NumberAnimation { duration: Theme.duration; easing.type: Theme.easing }
            }

            RowLayout {
                anchors.fill: parent
                spacing: Theme.spacing

                NavRail {
                    Layout.fillHeight: true
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Theme.spacing

                    // Kopfzeile mit Bereichsnamen und Warnhinweis.
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacing

                        Text {
                            text: {
                                const sections = Router.visibleSections;
                                return sections.length > 0
                                    ? sections[Math.min(Router.section, sections.length - 1)].title : "";
                            }
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontTitle
                            font.weight: Font.Light
                            color: Theme.text
                        }

                        Item { Layout.fillWidth: true }

                        // Sammelhinweis fuer Zustaende, die Aufmerksamkeit brauchen.
                        Rectangle {
                            visible: warningText.text.length > 0
                            implicitWidth: warningRow.implicitWidth + Theme.spacing * 2
                            implicitHeight: 30
                            radius: Theme.radiusSmall
                            color: Theme.withAlpha(Theme.warn, 0.14)
                            border.width: Theme.borderWidth
                            border.color: Theme.withAlpha(Theme.warn, 0.5)

                            RowLayout {
                                id: warningRow
                                anchors.centerIn: parent
                                spacing: Theme.spacingSmall

                                Text {
                                    text: Icons.warn
                                    font.family: Theme.iconFamily
                                    font.pixelSize: Theme.fontSmall
                                    color: Theme.warn
                                }

                                Text {
                                    id: warningText
                                    text: window.warnings.join("  ·  ")
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSmall
                                    color: Theme.warn
                                }
                            }
                        }
                    }

                    // Der eigentliche Seiteninhalt.
                    Loader {
                        id: pageLoader

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        sourceComponent: {
                            switch (Router.currentSection) {
                            case "system":      return systemPage;
                            case "network":     return networkPage;
                            case "power":       return powerPage;
                            case "environment": return environmentPage;
                            default:            return overviewPage;
                            }
                        }

                        // Nach jedem Seitenwechsel steht der Fokus wieder oben links.
                        onLoaded: focusTimer.restart()
                    }

                    // Fusszeile mit den wichtigsten Tastenkuerzeln.
                    Text {
                        Layout.fillWidth: true
                        text: "1–5 Bereich   ·   ←↓↑→ / HJKL navigieren   ·   Tab weiter   ·   "
                            + "Enter Details   ·   R aktualisieren   ·   Esc zurueck"
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontTiny
                        color: Theme.textFaint
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }

        // Detailansicht liegt ueber der Seite und faengt Esc zuerst ab.
        DetailHost {
            anchors.fill: parent
            visible: Router.detail !== ""
        }

        // --- Tastatur --------------------------------------------------------

        Keys.onPressed: event => {
            // In der Detailansicht sind nur Zurueck und Schliessen aktiv.
            if (Router.detail !== "") {
                if (event.key === Qt.Key_Escape) {
                    Router.closeDetail();
                    event.accepted = true;
                }
                return;
            }

            switch (event.key) {
            case Qt.Key_Escape:
                Router.back();
                break;

            case Qt.Key_Left:
            case Qt.Key_H:
                Navigation.move("left");
                break;
            case Qt.Key_Right:
            case Qt.Key_L:
                Navigation.move("right");
                break;
            case Qt.Key_Up:
            case Qt.Key_K:
                Navigation.move("up");
                break;
            case Qt.Key_Down:
            case Qt.Key_J:
                Navigation.move("down");
                break;

            case Qt.Key_Tab:
                Navigation.cycle(true);
                break;
            case Qt.Key_Backtab:
                Navigation.cycle(false);
                break;

            case Qt.Key_Return:
            case Qt.Key_Enter:
            case Qt.Key_Space:
                if (Navigation.current && Navigation.current.activated)
                    Navigation.current.activated();
                break;

            case Qt.Key_R:
                Backend.refresh();
                break;

            case Qt.Key_BracketLeft:
                Router.nextSection(-1);
                break;
            case Qt.Key_BracketRight:
                Router.nextSection(1);
                break;

            case Qt.Key_1:
            case Qt.Key_2:
            case Qt.Key_3:
            case Qt.Key_4:
            case Qt.Key_5:
                Router.selectSection(event.key - Qt.Key_1);
                break;

            default:
                return;
            }

            event.accepted = true;
        }
    }

    // --- Seiten --------------------------------------------------------------

    // Nur der aktive Bereich wird instanziiert; ein Wechsel verwirft den alten.
    Component { id: overviewPage;    OverviewPage {} }
    Component { id: systemPage;      SystemPage {} }
    Component { id: networkPage;     NetworkPage {} }
    Component { id: powerPage;       PowerPage {} }
    Component { id: environmentPage; EnvironmentPage {} }

    // --- Fokus und Zustand ---------------------------------------------------

    // Der Navigationsbereich ist der geladene Seiteninhalt: nur dessen Karten
    // sind mit den Pfeiltasten erreichbar.
    Timer {
        id: focusTimer
        interval: 40
        repeat: false
        onTriggered: {
            Navigation.scope = pageLoader.item;
            Navigation.focusFirst();
        }
    }

    Connections {
        target: Router

        function onOpened() {
            keyboardScope.forceActiveFocus();
            focusTimer.restart();
        }

        function onSectionChanged() {
            focusTimer.restart();
        }
    }

    // Zusammengefasste Warnungen fuer die Kopfzeile.
    readonly property var warnings: {
        const list = [];

        if (Backend.ready === false)
            list.push("Backend getrennt");
        if (Backend.network.connected === true && Backend.network.online === false)
            list.push("kein Internet");
        if (Backend.battery.critical === true)
            list.push("Akku kritisch");
        else if (Backend.battery.low === true)
            list.push("Akku niedrig");
        if (Backend.memory.usage >= Theme.threshold("memory_crit", 95))
            list.push("Arbeitsspeicher fast voll");
        if (Backend.disk.root && Backend.disk.root.usage >= Theme.threshold("disk_crit", 95))
            list.push("Datentraeger fast voll");
        if (Backend.cpu.temperature >= Theme.threshold("cpu_temp_crit", 92))
            list.push("CPU-Temperatur hoch");

        return list;
    }
}
