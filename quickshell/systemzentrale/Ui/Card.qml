import QtQuick
import QtQuick.Layouts
import "root:/Config"
import "root:/Services"

//
// Grundbaustein der Oberflaeche: eine fokussierbare Kachel mit Titel, Symbol,
// optionaler Statusmarkierung und optionaler Detailansicht.
//
Rectangle {
    id: root

    // Von Navigation gesammelt.
    property bool navFocusable: true

    property string title: ""
    property string icon: ""
    property string detailId: ""
    // Kurzer Statustext neben dem Titel - traegt die Bedeutung zusaetzlich zur Farbe.
    property string statusText: ""
    property color statusColor: Theme.inactive
    property bool showStatus: statusText.length > 0

    default property alias content: contentColumn.data

    signal activated()

    readonly property bool focused: activeFocus

    implicitHeight: header.height + contentColumn.implicitHeight + Theme.cardPadding * 2 + Theme.spacing

    color: focused ? Theme.surfaceRaised : Theme.surface
    radius: Theme.radius
    border.width: focused ? Theme.focusWidth : Theme.borderWidth
    border.color: focused ? Theme.borderFocus : Theme.border

    activeFocusOnTab: false

    Behavior on color {
        ColorAnimation { duration: Theme.durationFast }
    }
    Behavior on border.color {
        ColorAnimation { duration: Theme.durationFast }
    }

    // Dezente Akzentkante am oberen Rand, sobald die Karte fokussiert ist.
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.radius / 2
        height: 2
        radius: 1
        color: Theme.accent
        opacity: root.focused ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: Theme.durationFast }
        }
    }

    RowLayout {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.cardPadding
        spacing: Theme.spacingSmall

        Text {
            text: root.icon
            font.family: Theme.iconFamily
            font.pixelSize: Theme.fontLarge
            color: root.focused ? Theme.accent : Theme.textMuted
            visible: root.icon.length > 0
        }

        Text {
            text: root.title
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 0.8
            color: Theme.textMuted
            Layout.fillWidth: true
            elide: Text.ElideRight
        }

        // Statuspunkt plus Text: Farbe allein transportiert nie die Bedeutung.
        Row {
            spacing: Theme.spacingTiny
            visible: root.showStatus

            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: root.statusColor
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: root.statusText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontTiny
                color: root.statusColor
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Text {
            text: Icons.chevron
            font.family: Theme.iconFamily
            font.pixelSize: Theme.fontSmall
            color: Theme.textFaint
            visible: root.detailId.length > 0
            opacity: root.focused ? 1 : 0.45
        }
    }

    ColumnLayout {
        id: contentColumn
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Theme.cardPadding
        anchors.rightMargin: Theme.cardPadding
        anchors.bottomMargin: Theme.cardPadding
        anchors.topMargin: Theme.spacing
        spacing: Theme.spacingSmall
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        // Hover setzt den Tastaturfokus mit: Maus und Tastatur zeigen damit
        // immer auf dasselbe Element.
        onEntered: Navigation.focusItem(root)
        onClicked: root.activated()
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.activated();
            event.accepted = true;
        }
    }

    onActivated: {
        if (detailId.length > 0)
            Router.openDetail(detailId);
    }
}
