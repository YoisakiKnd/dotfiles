import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property int pad: 14
    property alias spacing: col.spacing
    property color cardColor: Theme.glassCard
    property color borderColor: Theme.borderSoft
    property int cardRadius: Theme.radius
    default property alias contentData: col.data

    color: root.cardColor
    border.color: root.borderColor
    border.width: 1
    radius: root.cardRadius
    implicitWidth: col.implicitWidth + root.pad * 2
    implicitHeight: col.implicitHeight + root.pad * 2

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: 8
    }
}
