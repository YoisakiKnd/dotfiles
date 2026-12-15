import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property string glyph: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property color tint: Theme.accent
    signal clicked()

    implicitHeight: 56
    radius: Theme.radiusSm
    color: root.active
        ? Theme.alpha(root.tint, 0.18)
        : (ma.containsMouse ? Theme.glassHi : Theme.alpha(Theme.bgBase, 0.35))
    border.color: root.active ? Theme.alpha(root.tint, 0.55) : Theme.borderSoft
    border.width: 1
    Behavior on color { ColorAnimation { duration: 140 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 10
        Rectangle {
            width: 34
            height: 34
            radius: 10
            color: root.active ? root.tint : Theme.alpha(Theme.text, 0.07)
            Text {
                anchors.centerIn: parent
                text: root.glyph
                color: root.active ? Theme.ink : Theme.textDim
                font.family: Theme.fontMono
                font.pixelSize: 17
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
                text: root.title
                color: Theme.text
                font.family: Theme.fontMono
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: root.subtitle
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 10
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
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
