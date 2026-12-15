import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    id: win
    property var screenInfo

    screen: screenInfo
    anchors { top: true; right: true }
    margins { top: Theme.barHeight + Theme.barMargin + 8; right: 10 }
    implicitWidth: 384
    implicitHeight: col.implicitHeight
    color: "transparent"

    WlrLayershell.namespace: "qs-notify"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    visible: Notify.popups.length > 0

    Column {
        id: col
        width: parent.width
        spacing: 8

        Repeater {
            model: Notify.popups
            delegate: Rectangle {
                id: card
                required property var modelData

                property bool entered: false
                width: col.width
                height: content.implicitHeight + 24
                radius: 14
                color: Theme.glassStrong
                border.width: 1
                border.color: card.modelData.urgency === NotificationUrgency.Critical
                    ? Theme.alpha(Theme.red, 0.72)
                    : Theme.border
                opacity: entered ? 1 : 0
                x: entered ? 0 : 20
                Behavior on opacity { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
                Behavior on x { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

                Component.onCompleted: enterTimer.restart()
                Timer {
                    id: enterTimer
                    interval: 16
                    onTriggered: card.entered = true
                }

                // 左侧语义强调条（紧急红 / 普通鼠尾草绿）
                Rectangle {
                    width: 3
                    height: Math.max(24, parent.height - 24)
                    radius: 1.5
                    anchors.left: parent.left
                    anchors.leftMargin: 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: card.modelData.urgency === NotificationUrgency.Critical ? Theme.red : Theme.accent
                    opacity: 0.85
                }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    anchors.topMargin: 1
                    height: 1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: Theme.glassSheen }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                Timer {
                    id: toastTimer
                    interval: Notify.popupTimeout(card.modelData)
                    running: interval > 0
                    onTriggered: Notify.toastTimeout(card.modelData)
                }

                MouseArea {
                    id: bgMa
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton
                    onContainsMouseChanged: {
                        if (toastTimer.interval > 0) toastTimer.running = !containsMouse
                    }
                    onClicked: Notify.remove(card.modelData)
                }

                ColumnLayout {
                    id: content
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Rectangle {
                            width: 34
                            height: 34
                            radius: 10
                            color: Theme.alpha(Theme.accent, 0.15)
                            Image {
                                id: iconImg
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                source: card.modelData.appIcon ? Quickshell.iconPath(card.modelData.appIcon, true) : ""
                                sourceSize.width: 40
                                sourceSize.height: 40
                                fillMode: Image.PreserveAspectFit
                                visible: status === Image.Ready
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: !iconImg.visible
                                text: ""
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: card.modelData.appName !== "" ? card.modelData.appName : "通知"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: card.modelData.summary
                                color: Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Rectangle {
                            width: 22
                            height: 22
                            radius: 7
                            color: closeMa.containsMouse ? Theme.alpha(Theme.text, 0.12) : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: ""
                                color: Theme.muted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                            MouseArea {
                                id: closeMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Notify.remove(card.modelData)
                            }
                        }
                    }

                    Text {
                        visible: card.modelData.body !== ""
                        text: card.modelData.body
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                        textFormat: Text.StyledText
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        visible: card.modelData.actions.length > 0
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: card.modelData.actions
                            delegate: Rectangle {
                                required property var modelData
                                Layout.preferredHeight: 26
                                Layout.preferredWidth: actionText.implicitWidth + 20
                                radius: 8
                                color: actionMa.containsMouse ? Theme.alpha(Theme.accent, 0.26) : Theme.alpha(Theme.accent, 0.12)
                                border.width: 1
                                border.color: Theme.alpha(Theme.accent, 0.35)
                                Text {
                                    id: actionText
                                    anchors.centerIn: parent
                                    text: modelData.text
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                }
                                MouseArea {
                                    id: actionMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Notify.invokeAction(card.modelData, modelData)
                                }
                            }
                        }
                        Item { Layout.fillWidth: true }
                    }
                }
            }
        }
    }
}
