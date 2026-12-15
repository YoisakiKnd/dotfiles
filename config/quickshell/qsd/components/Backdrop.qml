import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property var modelData

    screen: modelData
    anchors { top: true; left: true; right: true; bottom: true }
    margins { top: Theme.barHeight + Theme.barMargin + 8; left: 0; right: 0; bottom: 0 }

    color: "transparent"
    WlrLayershell.namespace: "qs-backdrop"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    visible: UiState.activePanel !== ""

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(6 / 255, 10 / 255, 8 / 255, 0.36)
        opacity: UiState.activePanel !== "" ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: UiState.closeAll()
    }
}
