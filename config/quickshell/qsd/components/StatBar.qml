import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property string glyph: ""
    property string label: ""
    property string valueText: ""
    property real fraction: 0
    property color color: Theme.accent
    property string extra: ""

    spacing: 4
    Layout.fillWidth: true

    RowLayout {
        Layout.fillWidth: true
        spacing: 6
        Text {
            text: root.glyph
            color: root.color
            font.family: Theme.fontMono
            font.pixelSize: 13
            Layout.alignment: Qt.AlignVCenter
        }
        Text {
            text: root.label
            color: Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: 12
        }
        Text {
            visible: root.extra !== ""
            text: root.extra
            color: Theme.muted
            font.family: Theme.fontMono
            font.pixelSize: 10
        }
        Item { Layout.fillWidth: true }
        Text {
            text: root.valueText
            color: Theme.text
            font.family: Theme.fontMono
            font.pixelSize: 11
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            Layout.maximumWidth: 250
            horizontalAlignment: Text.AlignRight
        }
    }

    Rectangle {
        Layout.fillWidth: true
        height: 5
        radius: 2.5
        color: Theme.alpha(Theme.text, 0.09)
        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.fraction))
            height: parent.height
            radius: 2.5
            color: root.color
            Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        }
    }
}
