import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"
import "root:/Ui"

//
// Ergebnis der Hardwareerkennung.
//
// Die Karte macht sichtbar, warum eine Funktion in der Oberflaeche fehlt: was
// hier grau ist, wird nirgends als Bedienelement angeboten. Nach dem MVP
// bekommen die gruenen Eintraege ihre Regler und Schalter.
//
Card {
    id: root

    readonly property var entries: [
        { key: "brightness",          label: "Displayhelligkeit",     hint: "backlight + brightnessctl" },
        { key: "external_brightness", label: "Externe Monitore",      hint: "ddcutil (DDC/CI)" },
        { key: "keyboard_backlight",  label: "Tastaturbeleuchtung",   hint: "leds + brightnessctl" },
        { key: "audio",               label: "Audio",                 hint: "wpctl / pactl" },
        { key: "media_player",        label: "Medienwiedergabe",      hint: "playerctl (MPRIS)" },
        { key: "power_profiles",      label: "Energieprofile",        hint: "power-profiles-daemon" },
        { key: "charge_limit",        label: "Ladegrenze",            hint: "charge_control_end_threshold" },
        { key: "network_manager",     label: "WLAN-Verwaltung",       hint: "nmcli" },
        { key: "bluetooth",           label: "Bluetooth",             hint: "bluetoothctl" },
        { key: "gpu",                 label: "GPU-Auslastung",        hint: "sysfs / nvidia-smi" },
        { key: "fan_sensors",         label: "Luefterdrehzahl",       hint: "hwmon fan*_input" },
        { key: "niri_ipc",            label: "Niri-IPC",              hint: "niri msg" }
    ]

    readonly property int supportedCount: entries.filter(entry => Backend.has(entry.key)).length

    title: "Hardware-Unterstuetzung"
    icon: Icons.system
    detailId: "hardware"
    statusText: supportedCount + " von " + entries.length
    statusColor: Theme.info

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingTiny

        Text {
            text: "Erkannt beim Start des Backends. Nicht unterstuetzte Funktionen "
                + "erscheinen nirgends als Bedienelement."
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontTiny
            color: Theme.textFaint
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            Layout.bottomMargin: Theme.spacingSmall
        }

        Repeater {
            model: root.entries

            delegate: RowLayout {
                required property var modelData

                readonly property bool supported: Backend.has(modelData.key)

                Layout.fillWidth: true
                spacing: Theme.spacingSmall

                Text {
                    text: supported ? Icons.ok : Icons.unavailable
                    font.family: Theme.iconFamily
                    font.pixelSize: Theme.fontSmall
                    color: supported ? Theme.ok : Theme.inactive
                }

                Text {
                    text: modelData.label
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSmall
                    color: supported ? Theme.text : Theme.textFaint
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: supported ? "verfuegbar" : "nicht verfuegbar"
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTiny
                    color: supported ? Theme.ok : Theme.inactive
                }
            }
        }
    }
}
