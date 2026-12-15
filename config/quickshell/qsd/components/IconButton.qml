import QtQuick

Item {
    id: root
    property string glyph: ""
    property string label: ""
    property color glyphColor: Theme.textDim
    property color labelColor: Theme.text
    property bool active: false
    property bool useAccentWhenActive: true
    property int glyphSize: 14
    property int labelSize: 12
    property int badge: 0
    signal clicked(var mouse)
    signal wheeled(int delta)

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 26

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusXs
        color: root.active
            ? Theme.alpha(root.useAccentWhenActive ? Theme.accent : root.glyphColor, 0.18)
            : (ma.containsMouse ? Theme.alpha(Theme.text, 0.09) : "transparent")
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 5
        Text {
            text: root.glyph
            visible: root.glyph !== ""
            color: root.active && root.useAccentWhenActive ? Theme.accent : root.glyphColor
            font.family: Theme.fontMono
            font.pixelSize: root.glyphSize
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: root.label
            visible: root.label !== ""
            color: root.active && root.useAccentWhenActive ? Theme.accentHi : root.labelColor
            font.family: Theme.fontMono
            font.pixelSize: root.labelSize
            font.weight: Font.Medium
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Rectangle {
        visible: root.badge > 0
        width: Math.max(14, badgeText.implicitWidth + 8)
        height: 14
        radius: 7
        color: Theme.accent
        border.color: Theme.glassStrong
        border.width: 1
        anchors.horizontalCenter: parent.right
        anchors.horizontalCenterOffset: -2
        anchors.verticalCenter: parent.top
        anchors.verticalCenterOffset: 3
        Text {
            id: badgeText
            anchors.centerIn: parent
            text: root.badge > 99 ? "99+" : String(root.badge)
            color: Theme.ink
            font.family: Theme.fontMono
            font.pixelSize: 9
            font.weight: Font.Bold
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => root.clicked(mouse)
        onWheel: (wheel) => root.wheeled(wheel.angleDelta.y)
    }
}
