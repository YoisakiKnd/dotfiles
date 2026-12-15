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

    property int gaps: 10
    property int cornerRadius: 10
    property real termOpacity: 0.92
    property real slowdown: 0.85
    property string mouseAccel: "flat"
    property bool tap: true
    property bool naturalScroll: true
    property bool dwt: true
    property string feedback: ""

    function refresh() {
        readProc.exec(["python3", Quickshell.shellDir + "/scripts/niri-settings.sh", "get"])
    }
    function consume(text) {
        var lines = (text || "").split("\n")
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim()
            var eq = line.indexOf("=")
            if (eq <= 0) continue
            var k = line.substring(0, eq)
            var v = line.substring(eq + 1)
            if (k === "gaps") page.gaps = parseInt(v) || 10
            else if (k === "corner_radius") page.cornerRadius = parseInt(v) || 10
            else if (k === "term_opacity") page.termOpacity = parseFloat(v) || 1.0
            else if (k === "slowdown") page.slowdown = parseFloat(v) || 1.0
            else if (k === "mouse_accel") page.mouseAccel = v
            else if (k === "tap") page.tap = v === "1"
            else if (k === "natural_scroll") page.naturalScroll = v === "1"
            else if (k === "dwt") page.dwt = v === "1"
        }
    }
    function applySetting(key, val, msg) {
        page.feedback = msg + "（已写入 config.kdl 并热重载）"
        writeProc.exec(["python3", Quickshell.shellDir + "/scripts/niri-settings.sh", "set", key, String(val)])
    }

    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: if (visible) refresh()

    property Process readProc: Process {
        id: readProc
        command: ["python3", Quickshell.shellDir + "/scripts/niri-settings.sh", "get"]
        stdout: StdioCollector { onStreamFinished: page.consume(this.text) }
    }
    property Process writeProc: Process {
        id: writeProc
        command: ["sh", "-c", "true"]
        stdout: StdioCollector {
            onStreamFinished: {
                var t = (this.text || "").trim()
                if (t.indexOf("ERR:") === 0) page.feedback = "校验失败，已自动放弃修改：" + t.substring(4)
            }
        }
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 窗口布局与圆角 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            Text {
                text: "Niri 窗口视觉与动画（实时热重载）"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "窗口间距 (gaps)"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: [0, 6, 10, 14, 18]
                    delegate: ActionPill {
                        required property int modelData
                        width: 52; height: 30
                        text: modelData + "px"
                        active: page.gaps === modelData
                        onClicked: {
                            page.gaps = modelData
                            page.applySetting("gaps", modelData, "窗口间距已设为 " + modelData + "px")
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "窗口圆角半径"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: [0, 6, 10, 14, 18]
                    delegate: ActionPill {
                        required property int modelData
                        width: 52; height: 30
                        text: modelData + "px"
                        active: page.cornerRadius === modelData
                        onClicked: {
                            page.cornerRadius = modelData
                            page.applySetting("corner_radius", modelData, "窗口圆角已设为 " + modelData + "px")
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "终端毛玻璃透明度"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: [0.82, 0.88, 0.92, 0.96, 1.0]
                    delegate: ActionPill {
                        required property real modelData
                        width: 54; height: 30
                        text: Math.round(modelData * 100) + "%"
                        active: Math.abs(page.termOpacity - modelData) < 0.015
                        onClicked: {
                            page.termOpacity = modelData
                            page.applySetting("term_opacity", modelData, "congminal 透明度已设为 " + Math.round(modelData * 100) + "%")
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "窗口动画节奏"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: [
                        { v: 0.50, l: "极速" },
                        { v: 0.85, l: "丝滑" },
                        { v: 1.00, l: "标准" },
                        { v: 1.30, l: "舒缓" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        width: 64; height: 30
                        text: modelData.l
                        active: Math.abs(page.slowdown - modelData.v) < 0.05
                        onClicked: {
                            page.slowdown = modelData.v
                            page.applySetting("slowdown", modelData.v, "动画节奏已设为 " + modelData.l + " (" + modelData.v + "×)")
                        }
                    }
                }
            }
        }

        // ---------- 鼠标与触控板 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            Text {
                text: "鼠标与触控板"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "鼠标加速模式"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                ActionPill {
                    width: 112; height: 30
                    text: "平直 (无加速)"
                    active: page.mouseAccel === "flat"
                    onClicked: {
                        page.mouseAccel = "flat"
                        page.applySetting("mouse_accel", "flat", "鼠标加速已关闭 (flat)")
                    }
                }
                ActionPill {
                    width: 112; height: 30
                    text: "自适应加速"
                    active: page.mouseAccel === "adaptive"
                    onClicked: {
                        page.mouseAccel = "adaptive"
                        page.applySetting("mouse_accel", "adaptive", "鼠标已切换为自适应加速")
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            ToggleRow {
                Layout.fillWidth: true
                label: "触控板轻触点击（Tap to Click）"
                checked: page.tap
                onToggled: (v) => {
                    page.tap = v
                    page.applySetting("tap", v ? "1" : "0", v ? "已开启触控板轻触点击" : "已关闭触控板轻触点击")
                }
            }
            ToggleRow {
                Layout.fillWidth: true
                label: "触控板自然滚动（Natural Scroll）"
                checked: page.naturalScroll
                onToggled: (v) => {
                    page.naturalScroll = v
                    page.applySetting("natural_scroll", v ? "1" : "0", v ? "已开启自然滚动" : "已关闭自然滚动")
                }
            }
            ToggleRow {
                Layout.fillWidth: true
                label: "打字时屏蔽触控板误触（DWT）"
                checked: page.dwt
                onToggled: (v) => {
                    page.dwt = v
                    page.applySetting("dwt", v ? "1" : "0", v ? "已开启打字防误触" : "已关闭打字防误触")
                }
            }
        }

        // ---------- 快捷操作 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "配置文件维护"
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
                    text: "热重载 niri 配置"
                    onClicked: {
                        Quickshell.execDetached(["niri", "msg", "action", "load-config-file"])
                        page.feedback = "已执行 niri 配置热重载"
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "打开 niri 配置目录"
                    onClicked: Quickshell.execDetached(["thunar", (Quickshell.env("HOME") || "/home/<user>") + "/.config/niri"])
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "恢复 Quickshell 默认"
                    danger: true
                    onClicked: {
                        Settings.reset()
                        page.feedback = "已恢复 Quickshell 默认外观设置"
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: page.feedback !== "" ? page.feedback : "每项修改均先通过 niri validate 校验后再写入 ~/.config/niri/config.kdl。"
            color: page.feedback !== "" ? Theme.accent : Theme.muted
            font.family: Theme.fontMono
            font.pixelSize: 10
            wrapMode: Text.WordWrap
        }
    }
}
