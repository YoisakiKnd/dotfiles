import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string label: ""
    property bool checked: false
    signal toggled(bool value)

    Layout.fillWidth: true
    spacing: 8

    Text {
        Layout.fillWidth: true
        text: root.label
        color: Theme.textDim
        font.family: Theme.fontMono
        font.pixelSize: 12
        elide: Text.ElideRight
    }
    Switch {
        checked: root.checked
        onToggled: (v) => root.toggled(v)
    }
}
