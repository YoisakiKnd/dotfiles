import QtQuick
import QtQuick.Layouts
import Quickshell

Flickable {
    id: page
    clip: true
    contentWidth: width
    contentHeight: col.implicitHeight + 6
    boundsBehavior: Flickable.StopAtBounds

    property string statusMsg: ""

    function applyCity() {
        var c = cityInput.text.trim()
        Settings.weatherCity = c
        page.statusMsg = "正在刷新天气…"
        Metrics.refreshWeather()
    }
    function resetAll() {
        Settings.reset()
        cityInput.text = Settings.weatherCity
        Quickshell.execDetached(["sh", Quickshell.shellDir + "/scripts/set-cursor-size.sh", String(Settings.cursorSize)])
        page.statusMsg = "已恢复默认设置"
        if (Settings.weatherEnabled) Metrics.refreshWeather()
    }

    onVisibleChanged: {
        if (visible) {
            page.statusMsg = ""
            if (cityInput) cityInput.text = Settings.weatherCity
        }
    }
    Component.onCompleted: {
        page.statusMsg = ""
        if (cityInput) cityInput.text = Settings.weatherCity
    }

    Connections {
        target: Settings
        function onWeatherCityChanged() {
            if (cityInput && !cityInput.activeFocus) cityInput.text = Settings.weatherCity
        }
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 顶栏显示 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "顶栏显示模块"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 18
                rowSpacing: 8

                ToggleRow {
                    label: "媒体信息"
                    checked: Settings.showMedia
                    onToggled: (v) => { Settings.showMedia = v; page.statusMsg = "已保存" }
                }
                ToggleRow {
                    label: "CPU / 内存"
                    checked: Settings.showStats
                    onToggled: (v) => { Settings.showStats = v; page.statusMsg = "已保存" }
                }
                ToggleRow {
                    label: "系统托盘"
                    checked: Settings.showTray
                    onToggled: (v) => { Settings.showTray = v; page.statusMsg = "已保存" }
                }
                ToggleRow {
                    label: "窗口标题"
                    checked: Settings.showWindowTitle
                    onToggled: (v) => { Settings.showWindowTitle = v; page.statusMsg = "已保存" }
                }
                ToggleRow {
                    label: "时钟日期"
                    checked: Settings.showDate
                    onToggled: (v) => { Settings.showDate = v; page.statusMsg = "已保存" }
                }
            }
        }

        // ---------- 天气 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    text: "天气小组件"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                Switch {
                    checked: Settings.weatherEnabled
                    onToggled: (v) => {
                        Settings.weatherEnabled = v
                        page.statusMsg = v ? "正在刷新天气…" : "天气已关闭"
                        if (v) Metrics.refreshWeather()
                    }
                }
            }

            RowLayout {
                visible: Settings.weatherEnabled
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: 9
                    color: Theme.alpha(Theme.bgDeep, 0.55)
                    border.width: 1
                    border.color: cityInput.activeFocus ? Theme.borderStrong : Theme.borderSoft

                    TextInput {
                        id: cityInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.ink
                        clip: true
                        onAccepted: page.applyCity()
                        Text {
                            visible: cityInput.text === ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: "城市（留空按 IP 自动定位）"
                            color: Theme.muted
                            font: cityInput.font
                        }
                    }
                }
                ActionPill {
                    width: 96
                    height: 34
                    text: "保存并刷新"
                    onClicked: page.applyCity()
                }
            }

            Text {
                visible: Settings.weatherEnabled
                Layout.fillWidth: true
                text: Metrics.weatherOk
                    ? (Metrics.weatherCity + " · " + Metrics.weatherTemp + " · 体感 " + Metrics.weatherFeels
                        + (Metrics.weatherUpdated !== "" ? " · " + Metrics.weatherUpdated : ""))
                    : (Metrics.weatherError !== "" ? Metrics.weatherError : "正在获取天气…")
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 10
                elide: Text.ElideRight
            }
        }

        // ---------- 快捷操作 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "快捷操作"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                ActionPill {
                    Layout.fillWidth: true
                    text: "重载 Quickshell"
                    onClicked: Quickshell.reload(false)
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "重载 niri 配置"
                    onClicked: {
                        Quickshell.execDetached(["niri", "msg", "action", "load-config-file"])
                        page.statusMsg = "已重载 niri 配置"
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "恢复默认设置"
                    danger: true
                    onClicked: page.resetAll()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                ActionPill {
                    Layout.fillWidth: true
                    text: "清空通知"
                    onClicked: {
                        Notify.clearAll()
                        page.statusMsg = "通知历史已清空"
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "清空剪贴板"
                    onClicked: {
                        Clip.wipe()
                        page.statusMsg = "剪贴板历史已清空"
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "打开配置目录"
                    onClicked: Quickshell.execDetached(["thunar", Quickshell.shellDir])
                }
            }

            Text {
                Layout.fillWidth: true
                text: page.statusMsg !== "" ? page.statusMsg : "设置自动保存到 settings.json · 主色 #a6d189"
                color: page.statusMsg !== "" ? Theme.accent : Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 10
                elide: Text.ElideRight
            }
        }
    }
}
