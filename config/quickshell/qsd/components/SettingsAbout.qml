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

    property var sysinfo: ({})
    property string feedback: ""

    function refresh() {
        sysinfoProc.exec(["sh", Quickshell.shellDir + "/scripts/sysinfo.sh"])
    }
    function consume(text) {
        var d = {}
        var lines = (text || "").split("\n")
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i]
            var eq = line.indexOf("=")
            if (eq <= 0) continue
            d[line.substring(0, eq)] = line.substring(eq + 1)
        }
        page.sysinfo = d
    }
    function copySummary() {
        var summary = [
            "OS: " + (page.sysinfo.os || "Fedora Linux 45"),
            "Kernel: " + (page.sysinfo.kernel || "--"),
            "Host: " + (page.sysinfo.host || "--"),
            "CPU: " + (page.sysinfo.cpu || "--"),
            "GPU: " + (page.sysinfo.gpu || "--"),
            "Memory: " + (Metrics.memUsed / 1048576).toFixed(1) + " / " + (Metrics.memTotal / 1048576).toFixed(1) + " GiB (" + Metrics.memPct + "%)",
            "Disk (/home): " + (Metrics.diskUsed / 1048576).toFixed(1) + " / " + (Metrics.diskTotal / 1048576).toFixed(1) + " GiB (" + Metrics.diskPct + "%)",
            "WM: " + (page.sysinfo.niri || "niri"),
            "Shell: " + (page.sysinfo.quickshell || "quickshell") + " (qsd)",
            "Theme: " + Settings.accentName + " (" + Settings.accentColor + ")"
        ].join("\n")
        Quickshell.execDetached(["sh", "-c", "printf '%s\n' \"$1\" | wl-copy", "sh", summary])
        page.feedback = "系统配置摘要已复制到剪贴板"
    }

    onVisibleChanged: if (visible) { page.feedback = ""; refresh() }
    Component.onCompleted: if (visible) { page.feedback = ""; refresh() }

    property Process sysinfoProc: Process {
        id: sysinfoProc
        command: ["sh", Quickshell.shellDir + "/scripts/sysinfo.sh"]
        stdout: StdioCollector { onStreamFinished: page.consume(this.text) }
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- Hero 顶部主机名片 ----------
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: heroRow.implicitHeight + 32
            radius: Theme.radius
            color: Theme.glassCard
            border.width: 1
            border.color: Theme.border

            // 渐变微光底
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: Theme.radius - 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.alpha(Theme.accent, 0.14) }
                    GradientStop { position: 0.55; color: "transparent" }
                    GradientStop { position: 1.0; color: Theme.alpha(Theme.teal, 0.10) }
                }
            }

            RowLayout {
                id: heroRow
                anchors.fill: parent
                anchors.margins: 16
                spacing: 14

                Rectangle {
                    width: 56
                    height: 56
                    radius: 16
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.accent }
                        GradientStop { position: 1.0; color: Theme.teal }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: Theme.ink
                        font.family: Theme.fontMono
                        font.pixelSize: 28
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text {
                            text: page.sysinfo.os || "Fedora Linux 45"
                            color: Theme.text
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        text: (page.sysinfo.host || "fedora") + " · 内核 " + (page.sysinfo.kernel || "--")
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            height: 20
                            width: upText.implicitWidth + 14
                            radius: 6
                            color: Theme.alpha(Theme.accent, 0.16)
                            border.width: 1
                            border.color: Theme.alpha(Theme.accent, 0.35)
                            Text {
                                id: upText
                                anchors.centerIn: parent
                                text: "已运行 " + (page.sysinfo.uptime || "--")
                                color: Theme.accentHi
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                        Rectangle {
                            height: 20
                            width: wmText.implicitWidth + 14
                            radius: 6
                            color: Theme.alpha(Theme.teal, 0.14)
                            border.width: 1
                            border.color: Theme.alpha(Theme.teal, 0.30)
                            Text {
                                id: wmText
                                anchors.centerIn: parent
                                text: (page.sysinfo.niri || "niri") + " · " + Quickshell.screens.length + " 屏"
                                color: Theme.teal
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                    }
                }

                ActionPill {
                    width: 96
                    height: 32
                    text: "复制摘要"
                    onClicked: page.copySummary()
                }
            }
        }

        // ---------- 2×2 实时硬件卡片 ----------
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 10

            // CPU
            Card {
                Layout.fillWidth: true
                pad: 12
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: " 处理器"; color: Theme.purple; font.family: Theme.fontMono; font.pixelSize: 11; font.weight: Font.DemiBold }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: Math.round(Metrics.cpu) + "%" + (Metrics.cpuTemp > 0 ? (" · " + Math.round(Metrics.cpuTemp) + "°C") : "")
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: page.sysinfo.cpu || "--"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Rectangle {
                    Layout.fillWidth: true; height: 5; radius: 2.5; color: Theme.alpha(Theme.text, 0.10)
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, Metrics.cpu / 100))
                        height: parent.height; radius: 2.5; color: Theme.purple
                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    }
                }
            }

            // GPU
            Card {
                Layout.fillWidth: true
                pad: 12
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "󰢮 独立显卡"; color: Theme.teal; font.family: Theme.fontMono; font.pixelSize: 11; font.weight: Font.DemiBold }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: (Metrics.gpuUtil >= 0 ? Math.round(Metrics.gpuUtil) + "%" : "--")
                            + (Metrics.gpuTemp > 0 ? (" · " + Math.round(Metrics.gpuTemp) + "°C") : "")
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: (page.sysinfo.gpu || "--")
                        + (Metrics.gpuMemTotal > 0 ? (" · " + (Metrics.gpuMemUsed / 1024).toFixed(1) + "/" + (Metrics.gpuMemTotal / 1024).toFixed(1) + "G") : "")
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Rectangle {
                    Layout.fillWidth: true; height: 5; radius: 2.5; color: Theme.alpha(Theme.text, 0.10)
                    Rectangle {
                        width: parent.width * (Metrics.gpuMemTotal > 0 ? Math.max(0, Math.min(1, Metrics.gpuMemUsed / Metrics.gpuMemTotal)) : 0)
                        height: parent.height; radius: 2.5; color: Theme.teal
                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    }
                }
            }

            // RAM
            Card {
                Layout.fillWidth: true
                pad: 12
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: " 内存"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 11; font.weight: Font.DemiBold }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: Metrics.memPct + "%"
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: (Metrics.memUsed / 1048576).toFixed(1) + " / " + (Metrics.memTotal / 1048576).toFixed(1) + " GiB"
                        + (Metrics.swapTotal > 0 ? (" · ZRAM " + (Metrics.swapUsed / 1048576).toFixed(1) + "G") : "")
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Rectangle {
                    Layout.fillWidth: true; height: 5; radius: 2.5; color: Theme.alpha(Theme.text, 0.10)
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, Metrics.memPct / 100))
                        height: parent.height; radius: 2.5; color: Theme.accent
                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    }
                }
            }

            // Disk
            Card {
                Layout.fillWidth: true
                pad: 12
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "󰋊 存储 /home"; color: Theme.blue; font.family: Theme.fontMono; font.pixelSize: 11; font.weight: Font.DemiBold }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: Metrics.diskPct + "%"
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: (Metrics.diskUsed / 1048576).toFixed(1) + " / " + (Metrics.diskTotal / 1048576).toFixed(1) + " GiB"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Rectangle {
                    Layout.fillWidth: true; height: 5; radius: 2.5; color: Theme.alpha(Theme.text, 0.10)
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, Metrics.diskPct / 100))
                        height: parent.height; radius: 2.5; color: Theme.blue
                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    }
                }
            }
        }

        // ---------- 桌面栈详情 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "桌面环境栈"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 16
                rowSpacing: 6

                Text { text: "Quickshell"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: page.sysinfo.quickshell || "--"; color: Theme.text; font.family: Theme.fontMono; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true }

                Text { text: "当前主色"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 11 }
                RowLayout {
                    spacing: 6
                    Rectangle { width: 12; height: 12; radius: 4; color: Theme.accent; border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.3) }
                    Text { text: Settings.accentName + " · " + Settings.accentColor; color: Theme.text; font.family: Theme.fontMono; font.pixelSize: 11 }
                }

                Text { text: "配置目录"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: Quickshell.shellDir; color: Theme.textDim; font.family: Theme.fontMono; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
            }
        }

        // ---------- 快捷键速查（键帽胶囊风）----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "常用快捷键速查（Mod = Super）"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 14
                rowSpacing: 7

                Repeater {
                    model: [
                        { k: "Mod + D", d: "应用启动器" },
                        { k: "Mod + Return", d: "终端 congminal" },
                        { k: "Mod + Shift + X", d: "控制中心" },
                        { k: "Mod + Shift + M", d: "系统仪表盘" },
                        { k: "Mod + Shift + N", d: "通知中心" },
                        { k: "Mod + Shift + C", d: "剪贴板历史" },
                        { k: "Mod + O", d: "窗口概览" },
                        { k: "Mod + E", d: "文件管理器" },
                        { k: "Mod + Shift + S", d: "选区截图复制" },
                        { k: "Mod + Shift + D", d: "屏幕标注开关" },
                        { k: "Super + Alt + L", d: "立即锁屏" },
                        { k: "Mod + Shift + /", d: "完整快捷键面板" }
                    ]
                    delegate: RowLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 8
                        Rectangle {
                            Layout.preferredWidth: 132
                            height: 22
                            radius: 6
                            color: Theme.alpha(Theme.accent, 0.12)
                            border.width: 1
                            border.color: Theme.alpha(Theme.accent, 0.30)
                            Text {
                                anchors.centerIn: parent
                                text: modelData.k
                                color: Theme.accentHi
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            text: modelData.d
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }

        // ---------- 维护与清理 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "系统维护与清理"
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
                    text: "重载 niri"
                    onClicked: {
                        Quickshell.execDetached(["niri", "msg", "action", "load-config-file"])
                        page.feedback = "已热重载 niri 配置"
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "清空通知"
                    onClicked: {
                        Notify.clearAll()
                        page.feedback = "通知历史已清空"
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "清空剪贴板"
                    onClicked: {
                        Clip.wipe()
                        page.feedback = "剪贴板历史已清空"
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                ActionPill {
                    Layout.fillWidth: true
                    text: "打开 qsd 配置目录"
                    onClicked: Quickshell.execDetached(["thunar", Quickshell.shellDir])
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "打开 Workspace"
                    onClicked: Quickshell.execDetached(["thunar", (Quickshell.env("HOME") || "/home/<user>") + "/Workspace"])
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "查看快捷键帮助"
                    onClicked: {
                        UiState.closeAll()
                        Quickshell.execDetached(["niri", "msg", "action", "show-hotkey-overlay"])
                    }
                }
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
