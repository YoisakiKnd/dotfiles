import QtQuick

Rectangle {
    id: root
    property string glyph: ""
    property string label: ""
    property color tint: Theme.textDim
    property bool armed: false
    signal clicked()

    implicitHeight: 44
    implicitWidth: 64
    radius: Theme.radiusSm
    color: root.armed
        ? Theme.alpha(Theme.red, 0.20)
        : (ma.containsMouse ? Theme.alpha(Theme.text, 0.09) : Theme.alpha(Theme.text, 0.04))
    border.width: 1
    border.color: root.armed ? Theme.alpha(Theme.red, 0.6) : Theme.borderSoft
    Behavior on color { ColorAnimation { duration: 140 } }

    Column {
        anchors.centerIn: parent
        spacing: 2
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.glyph
            color: root.armed ? Theme.red : root.tint
            font.family: Theme.fontMono
            font.pixelSize: 15
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.armed ? "确认?" : root.label
            color: root.armed ? Theme.red : Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: 10
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
