import QtQuick

Item {
    id: root
    property real value: 0          // 0..1（由绑定驱动，拖动时不覆盖绑定）
    property real dragValue: 0
    property bool dragging: false
    property color fillColor: Theme.accent
    property color trackColor: Theme.alpha(Theme.text, 0.12)
    signal moved(real v)

    readonly property real shown: Math.max(0, Math.min(1, dragging ? dragValue : value))
    implicitHeight: 24
    implicitWidth: 180

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: root.trackColor
        Rectangle {
            width: parent.width * root.shown
            height: parent.height
            radius: 3
            color: root.fillColor
            Behavior on width { enabled: !root.dragging; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        }
    }

    Rectangle {
        id: knob
        width: 14
        height: 14
        radius: 7
        color: Theme.text
        border.color: root.fillColor
        border.width: 2
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(root.width - width, root.width * root.shown - width / 2))
        scale: ma.pressed ? 1.15 : 1
        Behavior on scale { NumberAnimation { duration: 100 } }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: (mouse) => {
            root.dragging = true
            root.dragValue = Math.max(0, Math.min(1, mouse.x / root.width))
            root.moved(root.dragValue)
        }
        onPositionChanged: (mouse) => {
            if (!pressed) return
            root.dragValue = Math.max(0, Math.min(1, mouse.x / root.width))
            root.moved(root.dragValue)
        }
        onReleased: {
            root.dragging = false
        }
        onCanceled: {
            root.dragging = false
        }
    }
}
