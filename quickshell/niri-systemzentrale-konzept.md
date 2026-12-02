# Niri-Systemzentrale – Konzept und Planung

> Gemeinsames Arbeitsdokument. Dieses Dokument wird schrittweise erweitert und dient später als Grundlage für Design und Implementierung.

## 1. Zielbild

Eine per Quickbind aufrufbare Fullscreen-Systemzentrale für Niri, die:

- alle wichtigen Systeminformationen auf einen Blick zeigt,
- häufig benötigte Funktionen direkt steuerbar macht,
- vollständigen Maus- und Tastaturfokus erhält,
- schnell geöffnet und wieder geschlossen werden kann,
- im Normalzustand übersichtlich bleibt und Details erst bei Bedarf zeigt.

Die Hauptseite soll kein überladenes Monitoring-Dashboard sein. Sie zeigt den aktuellen Zustand und die wichtigsten Schalter. Ausführliche Informationen erscheinen in Detailansichten.

## 2. Grundverhalten

### Öffnen und Schließen

- Aufruf über einen frei wählbaren Niri-Quickbind
- Fullscreen-Overlay über allen Fenstern
- exklusiver Tastaturfokus
- vollständige Mausbedienung
- Hintergrund abdunkeln oder weichzeichnen
- `Esc` schließt eine Detailansicht beziehungsweise danach das Overlay
- derselbe Quickbind öffnet und schließt das Overlay
- optional: Schließen bei Fokusverlust

### Tastaturbedienung

- Pfeiltasten oder `H/J/K/L`: zwischen Bereichen navigieren
- `Tab` / `Shift+Tab`: nächstes oder vorheriges Bedienelement
- `Enter`: Card öffnen oder Aktion ausführen
- `Space`: ausgewählten Schalter umlegen
- `1–5`: Hauptbereich direkt auswählen
- `/`: Aktionen und Einstellungen durchsuchen
- `Esc`: zurück beziehungsweise schließen

### Mausbedienung

- Cards anklickbar
- Regler direkt bedienbar
- Scrollrad auf Audio- und Helligkeitsreglern
- optional: Rechtsklick öffnet Details oder ein Kontextmenü

## 3. Informationsbereiche

### 3.1 Netzwerk

- [ ] aktive Verbindung: WLAN oder Ethernet
- [ ] SSID beziehungsweise Netzwerkname
- [ ] Signalstärke
- [ ] aktuelle Downloadrate
- [ ] aktuelle Uploadrate
- [ ] Internet erreichbar: ja/nein
- [ ] lokale IP-Adresse
- [ ] Ping/Latenz
- [ ] öffentliche IP-Adresse – optional

### 3.2 Akku und Strom

- [ ] Akkustand in Prozent
- [ ] Zustand: lädt / entlädt / voll
- [ ] `TTF`: verbleibende Ladezeit
- [ ] `TTE`: verbleibende Laufzeit
- [ ] aktuelle Leistungsaufnahme in Watt
- [ ] Akkuzustand beziehungsweise verbleibende Kapazität
- [ ] aktives Energieprofil
- [ ] Warnung bei niedrigem Akkustand

### 3.3 CPU und GPU

- [ ] CPU-Auslastung gesamt
- [ ] CPU-Temperatur
- [ ] CPU-Takt – optional
- [ ] einzelne Kerne in der Detailansicht
- [ ] GPU-Auslastung – optional
- [ ] GPU-Temperatur – optional

### 3.4 Arbeitsspeicher und Datenträger

- [ ] RAM-Auslastung
- [ ] Swap-Auslastung
- [ ] belegter und freier Speicherplatz
- [ ] Datenträger als Tortendiagramm
- [ ] einzelne Laufwerke oder Partitionen in der Detailansicht
- [ ] aktuelle Lese-/Schreibrate – optional

### 3.5 Umgebung

- [ ] große Uhrzeit
- [ ] Datum und Wochentag
- [ ] aktueller Standort
- [ ] aktuelles Wetter
- [ ] Temperatur und gefühlte Temperatur
- [ ] Regenwahrscheinlichkeit
- [ ] kleine Stundenprognose
- [ ] Uhrzeit des Sonnenuntergangs
- [ ] verbleibende Zeit bis Sonnenuntergang
- [ ] Uhrzeit des Sonnenaufgangs – optional
- [ ] verbleibende Zeit bis Sonnenaufgang, wenn es bereits dunkel ist – optional
- [ ] Tageslichtstatus: Tag / Dämmerung / Nacht

Der Standort sollte wahlweise automatisch ermittelt oder fest konfiguriert werden können. Die Oberfläche zeigt keine unnötig genaue Position; Stadt beziehungsweise Region reichen aus.

### 3.6 System

- [ ] System-Uptime
- [ ] Hostname – optional

## 4. Steuerungsbereiche

### 4.1 Hardware-Steuerung

Die Systemzentrale soll als zentraler Hardware-Controller funktionieren. Bedienelemente werden nur angezeigt, wenn die jeweilige Hardware und eine zuverlässige Linux-Schnittstelle vorhanden sind.

#### Bildschirm und Anzeige

- [ ] Displayhelligkeit
- [ ] Helligkeit externer Monitore – sofern DDC/CI unterstützt wird
- [ ] Nachtmodus an/aus
- [ ] Farbtemperatur
- [ ] Bildschirm sperren
- [ ] internen Bildschirm ausschalten
- [ ] externe Displays erkennen
- [ ] Displayprofil auswählen
- [ ] Bildwiederholrate und Auflösung in der Detailansicht – sofern sicher umsetzbar

#### Audio

- [ ] Lautstärkeregler
- [ ] Ausgabe stummschalten / Mute
- [ ] Mikrofonlautstärke
- [ ] Mikrofon stummschalten
- [ ] aktuelles Ausgabegerät anzeigen
- [ ] Ausgabegerät wechseln
- [ ] aktuelles Eingabegerät anzeigen und wechseln
- [ ] Play/Pause
- [ ] vorheriger/nächster Titel
- [ ] aktuelle Medieninformationen

#### Tastatur und Eingabegeräte

- [ ] Tastaturbeleuchtung anpassen
- [ ] Tastaturbeleuchtung an/aus
- [ ] verfügbare Beleuchtungsstufen anzeigen
- [ ] Touchpad an/aus
- [ ] Natural Scrolling an/aus – optional
- [ ] Maus-/Touchpad-Geschwindigkeit – optional
- [ ] angeschlossene Eingabegeräte anzeigen

#### Kamera, Mikrofon und Funkhardware

- [ ] Kamera aktiv/deaktiviert anzeigen
- [ ] Kamera abschalten – sofern vom Gerät unterstützt
- [ ] Mikrofon aktiv/deaktiviert anzeigen
- [ ] Mikrofon zentral stummschalten
- [ ] WLAN-Hardware an/aus
- [ ] Bluetooth-Hardware an/aus
- [ ] Flugmodus

#### Leistung, Kühlung und Strom

- [ ] Energieprofil wechseln: Power Saver / Balanced / Performance
- [ ] Ladegrenze des Akkus setzen – sofern ASUS/Linux-Schnittstelle vorhanden
- [ ] Lüfterprofil wechseln – sofern unterstützt
- [ ] dedizierte GPU aktivieren/deaktivieren – falls vorhanden und sicher möglich
- [ ] USB-Geräte und Stromzustand anzeigen – optional
- [ ] Geräte nur bei vorhandener Steuerungsmöglichkeit als Schalter anzeigen

### 4.2 Medien

- [ ] aktuelle Wiedergabe mit Titel, Künstler und Cover
- [ ] Play/Pause
- [ ] vorheriger/nächster Titel
- [ ] Fortschrittsanzeige
- [ ] Medienanwendung öffnen

### 4.3 Verbindungen

- [ ] WLAN an/aus
- [ ] WLAN-Netzwerk auswählen
- [ ] Bluetooth an/aus
- [ ] Bluetooth-Geräte verbinden/trennen
- [ ] Flugmodus
- [ ] VPN verbinden/trennen

### 4.4 Energie und Sitzung

- [ ] Energieprofil wechseln
- [ ] Nicht-stören-Modus
- [ ] Sperren
- [ ] Suspend
- [ ] Abmelden
- [ ] Neustart
- [ ] Herunterfahren

Neustart, Abmelden und Herunterfahren benötigen eine kurze Bestätigung.

## 5. Aktivitäten und Diagnose

### Aktuelle Aktivitäten

- [ ] aktive Anwendungen
- [ ] Prozesse mit hoher CPU-Auslastung
- [ ] Prozesse mit hohem RAM-Verbrauch
- [ ] Prozesse mit hoher Netzwerkaktivität
- [ ] laufende Downloads – falls zuverlässig ermittelbar
- [ ] aktuelle Medienwiedergabe
- [ ] letzte Benachrichtigungen
- [ ] ausgewählten Prozess beenden – nur in Detailansicht

### Diagnose und Warnungen

- [ ] kein Internet
- [ ] ungewöhnlich hohe CPU-/GPU-Temperatur
- [ ] RAM fast voll
- [ ] Datenträger fast voll
- [ ] Akku niedrig
- [ ] Mikrofon aktiv
- [ ] ungewöhnlich hoher Energieverbrauch
- [ ] PipeWire oder WirePlumber nicht erreichbar
- [ ] fehlgeschlagene Benutzer- oder Systemdienste
- [ ] verfügbare Systemupdates

### Statusfarben

- **Grün:** normal
- **Orange:** Aufmerksamkeit empfohlen
- **Rot:** Eingriff erforderlich
- **Grau:** deaktiviert oder nicht verfügbar

Die Bedeutung darf nicht ausschließlich über Farben vermittelt werden; Icons und Text unterstützen den Status.

## 6. Persönliche Schnellaktionen

- [ ] Terminal öffnen
- [ ] Dateimanager öffnen
- [ ] Browser öffnen
- [ ] Screenshot erstellen
- [ ] Bildschirmaufnahme starten/stoppen
- [ ] Clipboard-Verlauf öffnen
- [ ] Color Picker starten
- [ ] Wallpaper wechseln
- [ ] Waybar neu starten
- [ ] Niri-Konfiguration neu laden
- [ ] Audio-Dienste neu starten
- [ ] Fokusmodus / Nicht stören
- [ ] Farbschema wechseln
- [ ] manuelles Farbschema aktivieren
- [ ] Pywal-Modus aktivieren
- [ ] Hell-/Dunkelmodus wechseln

## 7. Vorläufiges Layout

```text
┌──────────────┬──────────────────────────────┬──────────────┐
│ Netzwerk     │      Uhrzeit und Wetter      │ Akku/Strom   │
│ SSID         │          20:42               │ 73 %         │
│ ↓ 24 ↑ 3     │      Berlin · 19 °C          │ Entlädt 4 h  │
├──────────────┼──────────────────────────────┼──────────────┤
│ CPU          │                              │ Audio        │
│ Temperatur   │     Schnellaktionen          │ Lautstärke   │
│ RAM          │                              │ Mikrofon     │
│ Speicher     │                              │ Ausgabegerät │
├──────────────┴──────────────────────────────┴──────────────┤
│ Prozesse · Medien · Benachrichtigungen · Systemwarnungen   │
└─────────────────────────────────────────────────────────────┘
```

## 8. Informationshierarchie

### Immer sichtbar

- Uhrzeit und Wetter
- Standort und Zeit bis Sonnenuntergang
- Netzwerkstatus sowie Upload/Download
- Akkustand, Ladezustand und TTF/TTE
- CPU-Auslastung und Temperatur
- RAM- und Speicherbelegung
- Displayhelligkeit, Tastaturbeleuchtung, Lautstärke und Mute
- kritische Warnungen

### Erst in Detailansichten

- einzelne CPU-Kerne
- alle Prozesse
- alle Laufwerke und Partitionen
- vollständige Netzwerkinformationen
- Auswahl von WLAN-, Bluetooth- und Audiogeräten
- Dienstestatus und Diagnoseausgaben

## 9. Technische Richtung – noch nicht entschieden

### Option A: Quickshell

- sehr flexibel für interaktive Oberflächen
- gute Basis für Tastaturnavigation, Animationen und Zustandsverwaltung
- langfristig wahrscheinlich besser für eine vollständige Systemzentrale

### Option B: Eww

- vorhandene Erfahrungen und Teile des bisherigen Control Centers nutzbar
- schneller für eine erste Version
- komplexe Interaktion und Navigation können aufwendiger werden

### Noch zu klären

- [ ] Quickshell oder Eww?
- [ ] ein Overlay für alle Monitore oder nur den aktiven Monitor?
- [ ] welcher Niri-Quickbind?
- [ ] visueller Stil: Nocturne, Ghost Shell, Pywal oder neues Design?
- [ ] welche Informationen müssen wirklich permanent sichtbar sein?
- [ ] welche Aktionen benötigen eine Bestätigung?
- [ ] sollen Cards verschiebbar beziehungsweise konfigurierbar sein?
- [ ] Standort automatisch ermitteln oder fest konfigurieren?
- [ ] welche Hardware-Schnittstellen stellt das ASUS Vivobook tatsächlich bereit?

## 10. Umsetzungsschritte

- [x] Schritt 1: Funktionsumfang brainstormen
- [ ] Schritt 2: Funktionen priorisieren und MVP festlegen
- [ ] Schritt 3: Bedienkonzept und Navigation festlegen
- [ ] Schritt 4: Layout als Wireframe ausarbeiten
- [ ] Schritt 5: Quickshell gegen Eww entscheiden
- [ ] Schritt 6: Datenquellen und Systemkommandos festlegen
- [ ] Schritt 7: visuelles Design definieren
- [ ] Schritt 8: erste funktionierende Version implementieren
- [ ] Schritt 9: testen, vereinfachen und erweitern

## 11. Offene Ideen und Notizen

- Das Overlay soll sich eher wie ein Bestandteil des Systems als wie eine separate Anwendung anfühlen.
- Warnungen sollen sichtbar sein, aber die Oberfläche im Normalzustand nicht dominieren.
- Häufige Aktionen müssen mit höchstens ein bis zwei Eingaben erreichbar sein.
- Detaildaten sollen bei Bedarf erscheinen und die Hauptansicht nicht überladen.
- Datenquellen sollten möglichst ereignisbasiert arbeiten; kurze Polling-Intervalle nur dort verwenden, wo Livewerte nötig sind.

## 12. Änderungsprotokoll

### 2026-08-13

- initiales Brainstorming strukturiert
- Informations-, Steuerungs- und Diagnosebereiche angelegt
- offene technische und gestalterische Entscheidungen festgehalten
- Umgebung um Standort, Sonnenuntergang und Tageslichtstatus erweitert
- vollständigen Hardware-Steuerungsbereich ergänzt
