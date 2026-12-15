import QtQuick

Row {
    id: root
    property string outputName: ""
    spacing: 4

    Repeater {
        model: Niri.workspacesFor(root.outputName)
        delegate: Rectangle {
            id: pill
            required property var modelData

            readonly property bool focused: pill.modelData.is_focused === true
            readonly property bool urgent: pill.modelData.is_urgent === true
            readonly property bool occupied: pill.modelData.active_window_id !== null
                && pill.modelData.active_window_id !== undefined

            width: focused ? 38 : 26
            height: 24
            radius: Theme.radiusXs
            color: urgent
                ? Theme.red
                : (focused
                    ? Theme.accent
                    : (ma.containsMouse ? Theme.glassHi : Theme.alpha(Theme.text, 0.06)))
            border.width: focused || urgent ? 0 : 1
            border.color: ma.containsMouse ? Theme.border : Theme.borderSoft
            clip: true

            Behavior on width { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

            // 激活态 Sage Obsidian 鼠尾草绿 → 青碧渐变
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                opacity: pill.focused && !pill.urgent ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.accent }
                    GradientStop { position: 1.0; color: Theme.teal }
                }
            }

            Text {
                anchors.centerIn: parent
                text: pill.modelData.idx
                color: pill.focused || pill.urgent ? Theme.ink : (pill.occupied ? Theme.text : Theme.muted)
                font.family: Theme.fontMono
                font.pixelSize: 12
                font.weight: pill.focused ? Font.Bold : Font.Medium
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            // 非激活但已有窗口的工作区底部细指示条
            Rectangle {
                visible: !pill.focused && pill.occupied
                width: 10
                height: 2
                radius: 1
                color: Theme.alpha(Theme.accent, 0.88)
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
            }

            MouseArea {
                id: ma
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Niri.focusWorkspace(pill.modelData.idx)
            }
        }
    }
}
