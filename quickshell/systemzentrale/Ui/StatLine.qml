import QtQuick
import QtQuick.Layouts
import "root:/Config"

// Beschriftung links, Wert rechts. Der Standardbaustein in allen Karten.
RowLayout {
    id: root

    property string label: ""
    property string value: "–"
    property string icon: ""
    property color valueColor: Theme.text
    property bool mono: true

    Layout.fillWidth: true
    spacing: Theme.spacingSmall

    Text {
        text: root.icon
        font.family: Theme.iconFamily
        font.pixelSize: Theme.fontSmall
        color: Theme.textFaint
        visible: root.icon.length > 0
    }

    Text {
        text: root.label
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall
        color: Theme.textMuted
        Layout.fillWidth: true
        elide: Text.ElideRight
    }

    Text {
        text: root.value
        font.family: root.mono ? Theme.fontFamilyMono : Theme.fontFamily
        font.pixelSize: Theme.fontSmall
        color: root.valueColor
        horizontalAlignment: Text.AlignRight
    }
}
