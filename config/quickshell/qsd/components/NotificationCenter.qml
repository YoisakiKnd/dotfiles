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
    implicitWidth: 404
    implicitHeight: mainCol.implicitHeight + 28
    color: "transparent"

    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    visible: UiState.notifOpen

    property bool shown: false
    function startOpen() {
        shown = false
        // 打开通知中心时收起 toast（历史仍保留）
        Notify.popups = []
        openTimer.restart()
    }

    onVisibleChanged: {
        if (visible) startOpen()
        else shown = false
    }
    Component.onCompleted: {
        if (visible) startOpen()
    }
    Timer {
        id: openTimer
        interval: 20
        onTriggered: {
            win.shown = true
            card.forceActiveFocus()
        }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 16
        color: Theme.glassStrong
        border.color: Theme.border
        border.width: 1
        focus: true
        opacity: win.shown ? 1 : 0
        scale: win.shown ? 1 : 0.97
        transformOrigin: Item.TopRight
        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
        Keys.onEscapePressed: UiState.closeAll()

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

        ColumnLayout {
            id: mainCol
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            // ----- 头部 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: ""
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                }
                Text {
                    text: "通知中心"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                    font.weight: Font.Bold
                }
                Text {
                    visible: Notify.history.length > 0
                    text: Notify.history.length + " 条"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                }
                Item { Layout.fillWidth: true }
                IconButton {
                    glyph: ""
                    label: "勿扰"
                    active: Notify.dnd
                    glyphColor: Notify.dnd ? Theme.orange : Theme.textDim
                    labelColor: Notify.dnd ? Theme.orange : Theme.textDim
                    onClicked: Notify.dnd = !Notify.dnd
                }
                IconButton {
                    visible: Notify.history.length > 0
                    glyph: ""
                    label: "清除"
                    glyphColor: Theme.textDim
                    onClicked: Notify.clearAll()
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            // ----- 空状态 -----
            Item {
                visible: Notify.history.length === 0
                Layout.fillWidth: true
                Layout.preferredHeight: 170
                Column {
                    anchors.centerIn: parent
                    spacing: 10
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: ""
                        color: Theme.alpha(Theme.accent, 0.35)
                        font.family: Theme.fontMono
                        font.pixelSize: 36
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Notify.dnd ? "勿扰模式已开启" : "暂无通知"
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                    Text {
                        visible: Notify.dnd
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "新通知只会保存在历史中"
                        color: Theme.alpha(Theme.muted, 0.8)
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                }
            }

            // ----- 通知列表 -----
            ListView {
                id: list
                visible: Notify.history.length > 0
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(520, contentHeight)
                clip: true
                spacing: 8
                boundsBehavior: Flickable.StopAtBounds
                model: Notify.history

                delegate: Rectangle {
                    id: itemCard
                    required property var modelData

                    width: list.width
                    height: itemContent.implicitHeight + 24
                    radius: 12
                    color: Theme.glassCard
                    border.width: 1
                    border.color: itemCard.modelData.urgency === NotificationUrgency.Critical
                        ? Theme.alpha(Theme.red, 0.6)
                        : Theme.borderSoft

                    ColumnLayout {
                        id: itemContent
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 30
                                height: 30
                                radius: 9
                                color: Theme.alpha(Theme.accent, 0.14)
                                Image {
                                    id: itemIcon
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 18
                                    source: itemCard.modelData.appIcon ? Quickshell.iconPath(itemCard.modelData.appIcon, true) : ""
                                    sourceSize.width: 36
                                    sourceSize.height: 36
                                    fillMode: Image.PreserveAspectFit
                                    visible: status === Image.Ready
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: !itemIcon.visible
                                    text: ""
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: itemCard.modelData.appName !== "" ? itemCard.modelData.appName : "通知"
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: itemCard.modelData.summary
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
                                color: itemCloseMa.containsMouse ? Theme.alpha(Theme.text, 0.12) : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    text: ""
                                    color: Theme.muted
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                }
                                MouseArea {
                                    id: itemCloseMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Notify.remove(itemCard.modelData)
                                }
                            }
                        }

                        Text {
                            visible: itemCard.modelData.body !== ""
                            text: itemCard.modelData.body
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            maximumLineCount: 5
                            elide: Text.ElideRight
                            textFormat: Text.StyledText
                            Layout.fillWidth: true
                        }

                        RowLayout {
                            visible: itemCard.modelData.actions.length > 0
                            Layout.fillWidth: true
                            spacing: 6
                            Repeater {
                                model: itemCard.modelData.actions
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.preferredHeight: 26
                                    Layout.preferredWidth: itemActionText.implicitWidth + 20
                                    radius: 8
                                    color: itemActionMa.containsMouse
                                        ? Theme.alpha(Theme.accent, 0.26)
                                        : Theme.alpha(Theme.accent, 0.12)
                                    border.width: 1
                                    border.color: Theme.alpha(Theme.accent, 0.35)
                                    Text {
                                        id: itemActionText
                                        anchors.centerIn: parent
                                        text: modelData.text
                                        color: Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: 11
                                    }
                                    MouseArea {
                                        id: itemActionMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Notify.invokeAction(itemCard.modelData, modelData)
                                    }
                                }
                            }
                            Item { Layout.fillWidth: true }
                        }
                    }
                }
            }

            // ----- 底部提示 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "点击  关闭单条通知"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
                Item { Layout.fillWidth: true }
                Text {
                    visible: Notify.dnd
                    text: "勿扰模式开启中"
                    color: Theme.orange
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }
        }
    }
}
