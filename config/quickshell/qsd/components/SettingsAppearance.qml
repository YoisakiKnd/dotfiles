import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Flickable {
    id: page
    clip: true
    contentWidth: width
    contentHeight: col.implicitHeight + 10
    boundsBehavior: Flickable.StopAtBounds

    property bool darkScheme: true
    property var wallpapers: []
    property string feedback: ""

    readonly property var accentPresets: [
        { name: "鼠尾草绿", hex: "#a6d189", hi: "#bde6a1" },
        { name: "青碧", hex: "#81c8be", hi: "#9ee2d8" },
        { name: "晴空蓝", hex: "#85c1dc", hi: "#a6d8ef" },
        { name: "柔紫", hex: "#ca9ee6", hi: "#dab8f0" },
        { name: "暖杏", hex: "#ef9f76", hi: "#f6bc9b" },
        { name: "珊瑚红", hex: "#e78284", hi: "#f3a3a5" }
    ]

    function fileBase(p) {
        if (!p) return ""
        var idx = p.lastIndexOf("/")
        return idx >= 0 ? p.substring(idx + 1) : p
    }
    function refresh() {
        infoProc.exec(["sh", Quickshell.shellDir + "/scripts/appearance-info.sh"])
        wpListProc.exec(["sh", Quickshell.shellDir + "/scripts/list-wallpapers.sh"])
        if (cityInput && !cityInput.activeFocus) cityInput.text = Settings.weatherCity
    }
    function applyWallpaper(path) {
        Settings.wallpaper = path
        Quickshell.execDetached(["sh", Quickshell.shellDir + "/scripts/set-wallpaper.sh", path])
        page.feedback = "壁纸已切换并同步至锁屏：" + fileBase(path)
    }
    function setDark(on) {
        page.darkScheme = on
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", on ? "prefer-dark" : "default"])
        page.feedback = on ? "GTK 应用已切换为深色偏好" : "GTK 应用已切换为浅色偏好"
    }
    function applyCursor(size) {
        var s = Math.max(24, Math.min(72, Math.round(size)))
        Settings.cursorSize = s
        Quickshell.execDetached(["sh", Quickshell.shellDir + "/scripts/set-cursor-size.sh", String(s)])
        page.feedback = "光标大小已设为 " + s + " px"
    }
    function applyCity() {
        var c = cityInput.text.trim()
        Settings.weatherCity = c
        page.feedback = "天气城市已保存，正在刷新…"
        Metrics.refreshWeather()
    }

    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: if (visible) refresh()

    property Process infoProc: Process {
        id: infoProc
        command: ["sh", Quickshell.shellDir + "/scripts/appearance-info.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = (this.text || "").split("\n")
                if (lines.length >= 1 && lines[0].trim() !== "") page.darkScheme = lines[0].trim() === "prefer-dark"
            }
        }
    }
    property Process wpListProc: Process {
        id: wpListProc
        command: ["sh", Quickshell.shellDir + "/scripts/list-wallpapers.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = (this.text || "").trim().split("\n").filter(function(l) { return l.trim() !== "" })
                page.wallpapers = lines
            }
        }
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 壁纸画廊 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    text: "壁纸画廊（桌面 + 锁屏同步）"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                ActionPill {
                    height: 26
                    width: 92
                    text: "打开壁纸目录"
                    onClicked: Quickshell.execDetached(["thunar", (Quickshell.env("HOME") || "/home/<user>") + "/Pictures/Wallpapers"])
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                rowSpacing: 10
                visible: page.wallpapers.length > 0

                Repeater {
                    model: page.wallpapers
                    delegate: Rectangle {
                        id: wpTile
                        required property string modelData
                        readonly property bool selected: Settings.wallpaper === modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 108
                        radius: 11
                        color: Theme.bgDeep
                        border.width: selected ? 2 : 1
                        border.color: selected ? Theme.accent : (wpMa.containsMouse ? Theme.border : Theme.borderSoft)
                        clip: true

                        Image {
                            anchors.fill: parent
                            anchors.margins: wpTile.selected ? 2 : 1
                            source: "file://" + wpTile.modelData
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 360
                            sourceSize.height: 220
                            asynchronous: true
                            cache: true
                        }

                        // 底部名称渐暗标签
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 28
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "transparent" }
                                GradientStop { position: 1.0; color: Qt.rgba(10 / 255, 14 / 255, 11 / 255, 0.88) }
                            }
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                Text {
                                    Layout.fillWidth: true
                                    text: page.fileBase(wpTile.modelData)
                                    color: Theme.text
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                }
                                Text {
                                    visible: wpTile.selected
                                    text: " 当前"
                                    color: Theme.accentHi
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        MouseArea {
                            id: wpMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.applyWallpaper(wpTile.modelData)
                        }
                    }
                }
            }

            Text {
                visible: page.wallpapers.length === 0
                text: "未在 ~/Pictures/Wallpapers 找到图片"
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 11
            }
        }

        // ---------- 主题色与毛玻璃 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            Text {
                text: "主题强调色与毛玻璃质感"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 8
                rowSpacing: 8

                Repeater {
                    model: page.accentPresets
                    delegate: Rectangle {
                        id: sw
                        required property var modelData
                        readonly property bool active: Settings.accentColor.toLowerCase() === modelData.hex.toLowerCase()

                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        radius: 10
                        color: active ? Theme.alpha(modelData.hex, 0.22) : (swMa.containsMouse ? Theme.alpha(Theme.text, 0.08) : Theme.alpha(Theme.text, 0.03))
                        border.width: active ? 1.5 : 1
                        border.color: active ? modelData.hex : Theme.borderSoft
                        Behavior on color { ColorAnimation { duration: 120 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8
                            Rectangle {
                                width: 16
                                height: 16
                                radius: 8
                                color: sw.modelData.hex
                                border.width: 1
                                border.color: Qt.rgba(1, 1, 1, 0.28)
                            }
                            Text {
                                Layout.fillWidth: true
                                text: sw.modelData.name
                                color: sw.active ? Theme.text : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                font.weight: sw.active ? Font.Bold : Font.Normal
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: swMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Settings.applyAccent(sw.modelData.hex, sw.modelData.hi, sw.modelData.name)
                                page.feedback = "Quickshell 主色已切换为 " + sw.modelData.name + "（" + sw.modelData.hex + "）"
                            }
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "毛玻璃通透度"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: [
                        { id: "clear", label: "清透" },
                        { id: "balanced", label: "均衡" },
                        { id: "deep", label: "深邃" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        width: 72
                        height: 30
                        text: modelData.label
                        active: Settings.glassPreset === modelData.id
                        onClicked: {
                            Settings.glassPreset = modelData.id
                            page.feedback = "毛玻璃通透度已设为：" + modelData.label
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "顶栏高度"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: [
                        { h: 34, label: "紧凑 34" },
                        { h: 38, label: "标准 38" },
                        { h: 42, label: "舒展 42" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        width: 82
                        height: 30
                        text: modelData.label
                        active: Settings.barHeight === modelData.h
                        onClicked: {
                            Settings.barHeight = modelData.h
                            page.feedback = "顶栏高度已设为 " + modelData.h + " px"
                        }
                    }
                }
            }
        }

        // ---------- 顶栏模块与天气 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "顶栏显示模块与天气"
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
                    label: "窗口标题"
                    checked: Settings.showWindowTitle
                    onToggled: (v) => Settings.showWindowTitle = v
                }
                ToggleRow {
                    label: "时钟日期"
                    checked: Settings.showDate
                    onToggled: (v) => Settings.showDate = v
                }
                ToggleRow {
                    label: "媒体播放"
                    checked: Settings.showMedia
                    onToggled: (v) => Settings.showMedia = v
                }
                ToggleRow {
                    label: "CPU / 内存"
                    checked: Settings.showStats
                    onToggled: (v) => Settings.showStats = v
                }
                ToggleRow {
                    label: "系统托盘"
                    checked: Settings.showTray
                    onToggled: (v) => Settings.showTray = v
                }
                ToggleRow {
                    label: "天气小组件"
                    checked: Settings.weatherEnabled
                    onToggled: (v) => {
                        Settings.weatherEnabled = v
                        if (v) Metrics.refreshWeather()
                    }
                }
            }

            RowLayout {
                visible: Settings.weatherEnabled
                Layout.fillWidth: true
                spacing: 6
                Layout.topMargin: 2

                Rectangle {
                    Layout.fillWidth: true
                    height: 32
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
                            text: "天气城市（如 Shanghai，留空自动定位）"
                            color: Theme.muted
                            font: cityInput.font
                        }
                    }
                }
                ActionPill {
                    width: 88
                    height: 32
                    text: "保存刷新"
                    onClicked: page.applyCity()
                }
            }
        }

        // ---------- 光标与 GTK ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "光标与 GTK 应用"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "光标大小（congmiao-cursors）"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                ActionPill {
                    width: 32; height: 28; text: "−"
                    onClicked: page.applyCursor(Settings.cursorSize - 4)
                }
                Text {
                    text: Settings.cursorSize + " px"
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    Layout.preferredWidth: 50
                    horizontalAlignment: Text.AlignHCenter
                }
                ActionPill {
                    width: 32; height: 28; text: "+"
                    onClicked: page.applyCursor(Settings.cursorSize + 4)
                }
            }

            ToggleRow {
                Layout.fillWidth: true
                label: "GTK 应用深色模式偏好（Thunar / pavucontrol）"
                checked: page.darkScheme
                onToggled: (v) => page.setDark(v)
            }
        }

        Text {
            Layout.fillWidth: true
            visible: page.feedback !== ""
            text: page.feedback
            color: Theme.accent
            font.family: Theme.fontMono
            font.pixelSize: 10
            elide: Text.ElideRight
        }
    }
}
