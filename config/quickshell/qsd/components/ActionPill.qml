import QtQuick

Rectangle {
    id: root
    property string text: ""
    property bool danger: false
    property bool active: false
    signal clicked()

    implicitHeight: 30
    implicitWidth: 100
    radius: 9
    color: root.active
        ? Theme.alpha(Theme.accent, 0.20)
        : (ma.containsMouse
            ? Theme.alpha(root.danger ? Theme.red : Theme.accent, 0.24)
            : Theme.alpha(Theme.text, 0.05))
    border.width: 1
    border.color: root.active
        ? Theme.alpha(Theme.accent, 0.6)
        : (ma.containsMouse
            ? Theme.alpha(root.danger ? Theme.red : Theme.accent, 0.5)
            : Theme.borderSoft)
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        anchors.centerIn: parent
        text: root.text
        color: root.active ? Theme.accentHi : (root.danger ? Theme.red : Theme.textDim)
        font.family: Theme.fontMono
        font.pixelSize: 11
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
