import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property var screenInfo

    readonly property int panelW: Math.min(1000, Math.max(760, (screenInfo ? screenInfo.width : 1706) - 80))
    readonly property int panelH: Math.min(720, Math.max(580, (screenInfo ? screenInfo.height : 1066) - 110))

    screen: screenInfo
    anchors { top: true; left: true; right: true }
    margins {
        top: Math.max(Theme.barHeight + Theme.barMargin + 14, Math.round(((screenInfo ? screenInfo.height : 1066) - panelH) / 2))
        left: Math.max(16, Math.round(((screenInfo ? screenInfo.width : 1706) - panelW) / 2))
        right: Math.max(16, Math.round(((screenInfo ? screenInfo.width : 1706) - panelW) / 2))
    }
    implicitHeight: panelH
    color: "transparent"

    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    visible: UiState.settingsOpen

    property alias tab: win._tab
    property string _tab: normalizeTab(UiState.settingsTab)
    on_TabChanged: UiState.settingsTab = _tab
    Connections {
        target: UiState
        function onSettingsTabChanged() {
            var nt = win.normalizeTab(UiState.settingsTab)
            if (win._tab !== nt) win._tab = nt
        }
    }

    function normalizeTab(t) {
        if (t === "bar") return "appearance"
        for (var i = 0; i < navItems.length; i++) {
            if (navItems[i].id === t) return t
        }
        return "appearance"
    }

    readonly property var navItems: [
        { id: "appearance", label: "外观与壁纸", sub: "壁纸 · 主色 · 顶栏", glyph: "" },
        { id: "niri",       label: "桌面与输入", sub: "布局 · 动画 · 触控板", glyph: "󰖲" },
        { id: "display",    label: "显示与护眼", sub: "多屏 · 亮度 · 色温", glyph: "" },
        { id: "sound",      label: "声音与混音", sub: "应用混音 · 设备", glyph: "" },
        { id: "network",    label: "网络",       sub: "Wi-Fi · IP 状态", glyph: "" },
        { id: "bluetooth",  label: "蓝牙",       sub: "扫描 · 配对 · 连接", glyph: "" },
        { id: "power",      label: "电源与设备", sub: "电池 · 键盘灯 · 锁屏", glyph: "" },
        { id: "about",      label: "关于与维护", sub: "硬件 · 快捷键 · 重载", glyph: "" }
    ]

    function currentNav() {
        for (var i = 0; i < navItems.length; i++) {
            if (navItems[i].id === win.tab) return navItems[i]
        }
        return navItems[0]
    }
    function openTab(t) {
        win.tab = normalizeTab(t)
        UiState.open("settings")
    }

    property bool shown: false
    onVisibleChanged: {
        if (visible) {
            shown = false
            openTimer.restart()
        } else {
            shown = false
        }
    }
    Component.onCompleted: {
        if (visible) {
            shown = false
            openTimer.restart()
        }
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
        radius: 18
        color: Theme.glassStrong
        border.color: Theme.border
        border.width: 1
        focus: true
        opacity: win.shown ? 1 : 0
        scale: win.shown ? 1 : 0.97
        transformOrigin: Item.Top
        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
        Keys.onEscapePressed: UiState.closeAll()

        // 顶部玻璃高光条
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 28
            anchors.rightMargin: 28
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
            spacing: 0

            // ================= 左侧导航栏 =================
            Rectangle {
                Layout.preferredWidth: 218
                Layout.minimumWidth: 218
                Layout.maximumWidth: 218
                Layout.fillHeight: true
                color: Qt.rgba(12 / 255, 16 / 255, 13 / 255, 0.42)
                radius: 18

                // 遮住右侧圆角，使分隔处呈直线
                Rectangle {
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    width: 18
                    color: parent.color
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 5

                    // 标题头
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Rectangle {
                            width: 34; height: 34; radius: 10
                            color: Theme.alpha(Theme.accent, 0.16)
                            border.width: 1
                            border.color: Theme.alpha(Theme.accent, 0.45)
                            Text {
                                anchors.centerIn: parent
                                text: ""
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 16
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: "系统设置"
                                color: Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 15
                                font.weight: Font.Bold
                            }
                            Text {
                                text: "niri · " + Settings.accentName
                                color: Theme.muted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // 迷你系统状态条
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        Layout.bottomMargin: 4
                        height: 30
                        radius: 9
                        color: Theme.alpha(Theme.text, 0.04)
                        border.width: 1
                        border.color: Theme.borderSoft

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 6
                            Text {
                                text: " " + Math.round(Metrics.cpu) + "%"
                                color: Theme.purple
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: " " + (Metrics.memUsed / 1048576).toFixed(1) + "G"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                width: 10; height: 10; radius: 5
                                color: Theme.accent
                                border.width: 1
                                border.color: Qt.rgba(1, 1, 1, 0.3)
                            }
                        }
                    }

                    // 分类列表
                    Repeater {
                        model: win.navItems
                        delegate: Rectangle {
                            id: navItem
                            required property var modelData
                            readonly property bool active: win.tab === modelData.id

                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: 11
                            color: active
                                ? Theme.alpha(Theme.accent, 0.16)
                                : (navMa.containsMouse ? Theme.alpha(Theme.text, 0.06) : "transparent")
                            border.width: active ? 1 : 0
                            border.color: Theme.alpha(Theme.accent, 0.36)
                            Behavior on color { ColorAnimation { duration: 120 } }

                            Rectangle {
                                visible: navItem.active
                                width: 3
                                height: 22
                                radius: 1.5
                                color: Theme.accent
                                anchors.left: parent.left
                                anchors.leftMargin: 3
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 10
                                spacing: 10
                                Text {
                                    text: navItem.modelData.glyph
                                    color: navItem.active ? Theme.accent : Theme.textDim
                                    font.family: Theme.fontMono
                                    font.pixelSize: 15
                                    Layout.preferredWidth: 18
                                    horizontalAlignment: Text.AlignHCenter
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        Layout.fillWidth: true
                                        text: navItem.modelData.label
                                        color: navItem.active ? Theme.accentHi : Theme.text
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12
                                        font.weight: navItem.active ? Font.Bold : Font.Medium
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: navItem.modelData.sub
                                        color: navItem.active ? Theme.textDim : Theme.muted
                                        font.family: Theme.fontMono
                                        font.pixelSize: 9
                                        elide: Text.ElideRight
                                    }
                                }
                            }

                            MouseArea {
                                id: navMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: win.tab = navItem.modelData.id
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // 底部快捷操作
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        ActionPill {
                            Layout.fillWidth: true
                            height: 28
                            text: "重载界面"
                            onClicked: Quickshell.reload(false)
                        }
                        ActionPill {
                            width: 60
                            height: 28
                            text: "Esc 关"
                            onClicked: UiState.closeAll()
                        }
                    }
                }
            }

            // ================= 分隔线 =================
            Rectangle {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                color: Theme.divider
            }

            // ================= 右侧内容区 =================
            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 120
                Layout.fillHeight: true
                spacing: 0

                // 页头
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 62
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 16
                        spacing: 10
                        Rectangle {
                            width: 34; height: 34; radius: 10
                            color: Theme.alpha(Theme.accent, 0.14)
                            Text {
                                anchors.centerIn: parent
                                text: win.currentNav().glyph
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 16
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                Layout.fillWidth: true
                                text: win.currentNav().label
                                color: Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 16
                                font.weight: Font.Bold
                            }
                            Text {
                                Layout.fillWidth: true
                                text: win.currentNav().sub
                                color: Theme.muted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                        Rectangle {
                            width: 30; height: 30; radius: 9
                            color: closeMa.containsMouse ? Theme.alpha(Theme.text, 0.12) : Theme.alpha(Theme.text, 0.04)
                            border.width: 1
                            border.color: Theme.borderSoft
                            Text {
                                anchors.centerIn: parent
                                text: ""
                                color: Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                            }
                            MouseArea {
                                id: closeMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: UiState.closeAll()
                            }
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.divider
                }

                // 动态按需加载各页面
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    function pageUrl(t) {
                        if (t === "appearance") return "SettingsAppearance.qml"
                        if (t === "niri") return "SettingsNiri.qml"
                        if (t === "display") return "SettingsDisplay.qml"
                        if (t === "sound") return "SettingsSound.qml"
                        if (t === "network") return "SettingsNetwork.qml"
                        if (t === "bluetooth") return "SettingsBluetooth.qml"
                        if (t === "power") return "SettingsPower.qml"
                        if (t === "about") return "SettingsAbout.qml"
                        return "SettingsAppearance.qml"
                    }

                    Loader {
                        id: pageLoader
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 16
                        anchors.topMargin: 14
                        anchors.bottomMargin: 14
                        source: parent.pageUrl(win.tab)
                        opacity: status === Loader.Ready ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    }
                }
            }
        }
    }
}
