import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property var screenInfo

    screen: screenInfo
    anchors { bottom: true; left: true; right: true }
    margins {
        bottom: 72
        left: Math.max(0, Math.round(((screenInfo ? screenInfo.width : 1920) - 336) / 2))
        right: Math.max(0, Math.round(((screenInfo ? screenInfo.width : 1920) - 336) / 2))
    }
    implicitHeight: 66
    color: "transparent"

    WlrLayershell.namespace: "qs-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    visible: UiState.osdVisible || hideTimer.running

    property bool shown: false
    Connections {
        target: UiState
        function onOsdVisibleChanged() {
            if (UiState.osdVisible) {
                hideTimer.stop()
                showTimer.restart()
            } else {
                showTimer.stop()
                win.shown = false
                hideTimer.restart()
            }
        }
    }
    Timer {
        id: showTimer
        interval: 16
        onTriggered: win.shown = true
    }
    Timer {
        id: hideTimer
        interval: 170
    }

    readonly property color kindColor: {
        if (UiState.osdKind === "brightness") return Theme.yellow
        if (UiState.osdKind === "mic") return Theme.teal
        return Theme.blue
    }
    readonly property color kindColorEnd: {
        if (UiState.osdKind === "brightness") return Theme.orange
        if (UiState.osdKind === "mic") return Theme.accent
        return Theme.teal
    }
    readonly property string kindGlyph: {
        if (UiState.osdKind === "brightness") return "󰃠"
        if (UiState.osdKind === "mic") return UiState.osdMuted ? "" : ""
        if (UiState.osdMuted) return "󰖁"
        return UiState.osdValue <= 0.33 ? "󰕿" : (UiState.osdValue <= 0.66 ? "󰖀" : "󰕾")
    }
    readonly property string kindLabel: {
        if (UiState.osdKind === "brightness") return "亮度"
        if (UiState.osdKind === "mic") return "麦克风"
        return "音量"
    }
    readonly property real shownValue: UiState.osdMuted ? 0 : UiState.osdValue

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Theme.glassStrong
        border.color: Theme.border
        border.width: 1
        opacity: win.shown ? 1 : 0
        scale: win.shown ? 1 : 0.94
        transformOrigin: Item.Bottom
        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.topMargin: 1
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: Theme.glassSheen }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 11
                color: Theme.alpha(UiState.osdMuted ? Theme.muted : win.kindColor, 0.14)
                border.width: 1
                border.color: Theme.alpha(UiState.osdMuted ? Theme.muted : win.kindColor, 0.28)
                Text {
                    anchors.centerIn: parent
                    text: win.kindGlyph
                    color: UiState.osdMuted ? Theme.muted : win.kindColor
                    font.family: Theme.fontMono
                    font.pixelSize: 18
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: win.kindLabel
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.Medium
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: UiState.osdMuted ? "静音" : Math.round(win.shownValue * 100) + "%"
                        color: UiState.osdMuted ? Theme.muted : Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        font.weight: Font.Bold
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 6
                    radius: 3
                    color: Theme.alpha(Theme.text, 0.12)
                    clip: true
                    Rectangle {
                        width: parent.width * win.shownValue
                        height: parent.height
                        radius: 3
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: UiState.osdMuted ? Theme.muted : win.kindColor }
                            GradientStop { position: 1.0; color: UiState.osdMuted ? Theme.muted : win.kindColorEnd }
                        }
                        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    }
                }
            }
        }
    }
}
