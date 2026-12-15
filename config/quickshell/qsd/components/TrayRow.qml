import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

Row {
    id: root
    property var parentWindow: null
    spacing: 2

    Repeater {
        model: SystemTray.items
        delegate: Item {
            id: trayItem
            required property var modelData

            readonly property string tipTitle: {
                var t = trayItem.modelData.tooltipTitle || ""
                if (t.trim() !== "") return t.trim()
                var title = trayItem.modelData.title || ""
                if (title.trim() !== "") return title.trim()
                return trayItem.modelData.id || ""
            }
            readonly property string tipDesc: (trayItem.modelData.tooltipDescription || "").trim()
            readonly property bool hasTip: tipTitle !== "" || tipDesc !== ""
            property bool tipOpen: false

            width: 24
            height: 26

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 2
                anchors.bottomMargin: 2
                radius: 6
                color: trayMa.containsMouse ? Theme.alpha(Theme.text, 0.11) : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }
            }

            Image {
                id: img
                anchors.centerIn: parent
                width: 16
                height: 16
                source: trayItem.modelData.icon ? trayItem.modelData.icon : ""
                sourceSize.width: 32
                sourceSize.height: 32
                fillMode: Image.PreserveAspectFit
                visible: status === Image.Ready
            }

            Text {
                anchors.centerIn: parent
                visible: !img.visible
                text: ""
                color: Theme.textDim
                font.family: Theme.fontMono
                font.pixelSize: 14
            }

            Timer {
                id: tipDelay
                interval: 260
                onTriggered: {
                    if (trayMa.containsMouse && trayItem.hasTip && UiState.activePanel === "") {
                        trayItem.tipOpen = true
                    }
                }
            }

            PopupWindow {
                id: tipPopup
                visible: trayItem.tipOpen && trayItem.hasTip && UiState.activePanel === ""
                anchor.window: root.parentWindow
                anchor.item: trayItem
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
                anchor.margins.top: 8
                implicitWidth: Math.min(280, tipCol.implicitWidth + 20)
                implicitHeight: tipCol.implicitHeight + 14
                color: "transparent"

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: Theme.glassStrong
                    border.color: Theme.border
                    border.width: 1

                    Column {
                        id: tipCol
                        anchors.centerIn: parent
                        width: Math.min(260, Math.max(tipTitleText.implicitWidth, tipDescText.implicitWidth))
                        spacing: 3

                        Text {
                            id: tipTitleText
                            visible: trayItem.tipTitle !== ""
                            width: parent.width
                            text: trayItem.tipTitle
                            color: Theme.text
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            wrapMode: Text.WordWrap
                        }
                        Text {
                            id: tipDescText
                            visible: trayItem.tipDesc !== ""
                            width: parent.width
                            text: trayItem.tipDesc
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            MouseArea {
                id: trayMa
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onContainsMouseChanged: {
                    if (containsMouse) {
                        tipDelay.restart()
                    } else {
                        tipDelay.stop()
                        trayItem.tipOpen = false
                    }
                }
                onClicked: (mouse) => {
                    trayItem.tipOpen = false
                    if (mouse.button === Qt.RightButton) {
                        if (trayItem.modelData.secondaryActivate) trayItem.modelData.secondaryActivate()
                    } else {
                        if (trayItem.modelData.activate) trayItem.modelData.activate()
                    }
                }
                onWheel: (wheel) => {
                    if (trayItem.modelData.scroll) trayItem.modelData.scroll(wheel.angleDelta.y > 0 ? 1 : -1, false)
                }
            }
        }
    }
}
