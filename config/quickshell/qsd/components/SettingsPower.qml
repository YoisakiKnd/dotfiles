import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Flickable {
    id: page
    clip: true
    contentWidth: width
    contentHeight: col.implicitHeight + 10
    boundsBehavior: Flickable.StopAtBounds

    readonly property var bat: UPower.displayDevice
    readonly property bool batPresent: (bat && bat.isPresent) || Metrics.batPct >= 0
    readonly property real batPct: (bat && bat.isPresent) ? bat.percentage * 100 : Math.max(0, Metrics.batPct)
    readonly property int batStateNum: (bat && bat.isPresent) ? bat.state : -1
    readonly property string batStateText: {
        if (batStateNum === 1) return "充电中"
        if (batStateNum === 2) return "放电中"
        if (batStateNum === 4) return "已充满"
        if (batStateNum === 5) return "已接通电源"
        if (batStateNum === 6) return "待放电"
        return Metrics.batStatus !== "" ? Metrics.batStatus : "未知"
    }
    readonly property string batTimeText: {
        var h = -1
        if (bat && bat.timeToEmpty > 0) h = bat.timeToEmpty / 3600
        else if (bat && bat.timeToFull > 0) h = bat.timeToFull / 3600
        else if (Metrics.batHours > 0) h = Metrics.batHours
        if (h < 0) return "--"
        var hh = Math.floor(h)
        var mm = Math.round((h - hh) * 60)
        return hh + " 小时 " + mm + " 分"
    }
    readonly property string batHealthText: {
        if (!bat || !bat.healthSupported) return "--"
        var p = bat.healthPercentage
        if (p <= 1) p = p * 100
        return Math.round(p) + "%"
    }

    property string acpiProfile: "--"
    property string chargeLimit: "--"
    property int kbdCur: 0
    property int kbdMax: 3
    property int lockMin: 10
    property int offMin: 15
    property string feedback: ""

    function refresh() {
        hwProc.exec(["sh", Quickshell.shellDir + "/scripts/power-tools.sh", "info"])
        idleProc.exec(["python3", Quickshell.shellDir + "/scripts/niri-settings.sh", "get"])
    }
    function setKbd(lvl) {
        page.kbdCur = lvl
        Quickshell.execDetached(["sh", Quickshell.shellDir + "/scripts/power-tools.sh", "kbd", String(lvl)])
        page.feedback = lvl === 0 ? "键盘背光已关闭" : ("键盘背光已设为 " + lvl + " 档")
    }
    function applyIdle(lm, om) {
        page.lockMin = lm
        page.offMin = om
        Quickshell.execDetached(["python3", Quickshell.shellDir + "/scripts/niri-settings.sh", "set", "idle", lm + "," + om])
        page.feedback = "空闲策略已更新并立即生效（锁屏 " + (lm > 0 ? lm + " 分" : "关") + " / 息屏 " + (om > 0 ? om + " 分" : "关") + "）"
    }

    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: if (visible) refresh()

    property Process hwProc: Process {
        id: hwProc
        command: ["sh", Quickshell.shellDir + "/scripts/power-tools.sh", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = (this.text || "").split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var ln = lines[i].trim()
                    var eq = ln.indexOf("=")
                    if (eq <= 0) continue
                    var k = ln.substring(0, eq)
                    var v = ln.substring(eq + 1)
                    if (k === "profile") page.acpiProfile = v
                    else if (k === "charge_limit") page.chargeLimit = v
                    else if (k === "kbd_cur") page.kbdCur = parseInt(v) || 0
                    else if (k === "kbd_max") page.kbdMax = parseInt(v) || 3
                }
            }
        }
    }
    property Process idleProc: Process {
        id: idleProc
        command: ["python3", Quickshell.shellDir + "/scripts/niri-settings.sh", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = (this.text || "").split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var ln = lines[i].trim()
                    if (ln.indexOf("lock_min=") === 0) page.lockMin = parseInt(ln.substring(9)) || 0
                    else if (ln.indexOf("off_min=") === 0) page.offMin = parseInt(ln.substring(8)) || 0
                }
            }
        }
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 电池与华硕电源状态 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: "电池与华硕电源管理"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: page.batStateText + " · 剩余 " + page.batTimeText
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                }
                Text {
                    text: page.batPresent ? Math.round(page.batPct) + "%" : "--"
                    color: page.batPct <= 15 ? Theme.red : Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 28
                    font.weight: Font.Bold
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 8
                radius: 4
                color: Theme.alpha(Theme.text, 0.10)
                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, page.batPct / 100))
                    height: parent.height
                    radius: 4
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: page.batPct <= 15 ? Theme.red : Theme.accent }
                        GradientStop { position: 1.0; color: page.batPct <= 15 ? Theme.orange : Theme.teal }
                    }
                    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 4
                columnSpacing: 10
                rowSpacing: 4
                Text { text: "ACPI 性能档"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 10 }
                Text { text: page.acpiProfile; color: Theme.text; font.family: Theme.fontMono; font.pixelSize: 11; font.weight: Font.DemiBold }
                Text { text: "电池养护上限"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 10 }
                Text { text: page.chargeLimit !== "--" ? page.chargeLimit + "%" : "--"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 11; font.weight: Font.DemiBold }
                Text { text: "电池健康度"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 10 }
                Text { text: page.batHealthText; color: Theme.text; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: "满电容量"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 10 }
                Text {
                    text: (page.bat && page.bat.energyCapacity > 0) ? page.bat.energyCapacity.toFixed(1) + " Wh" : "--"
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                }
            }

            ActionPill {
                Layout.fillWidth: true
                text: "打开 G-Helper Linux（切换风扇曲线 / 性能模式 / 充电上限）"
                onClicked: Quickshell.execDetached(["sh", Quickshell.shellDir + "/scripts/power-tools.sh", "ghelper"])
            }
        }

        // ---------- ASUS 键盘背光 ----------
        Card {
            visible: page.kbdCur >= 0
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "ASUS 键盘背光（asus::kbd_backlight）"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: [
                        { v: 0, l: "关闭" },
                        { v: 1, l: "1 档 · 微亮" },
                        { v: 2, l: "2 档 · 中亮" },
                        { v: 3, l: "3 档 · 最亮" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 32
                        text: modelData.l
                        active: page.kbdCur === modelData.v
                        onClicked: page.setKbd(modelData.v)
                    }
                }
            }
        }

        // ---------- 空闲锁屏与息屏时间（swayidle）----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            Text {
                text: "空闲自动锁屏与息屏（实时生效并持久化）"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "自动锁屏"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    Layout.preferredWidth: 66
                }
                Repeater {
                    model: [
                        { m: 5, l: "5 分钟" },
                        { m: 10, l: "10 分钟" },
                        { m: 15, l: "15 分钟" },
                        { m: 30, l: "30 分钟" },
                        { m: 0, l: "关闭" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 30
                        text: modelData.l
                        active: page.lockMin === modelData.m
                        onClicked: page.applyIdle(modelData.m, page.offMin)
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "关闭屏幕"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    Layout.preferredWidth: 66
                }
                Repeater {
                    model: [
                        { m: 10, l: "10 分钟" },
                        { m: 15, l: "15 分钟" },
                        { m: 30, l: "30 分钟" },
                        { m: 60, l: "60 分钟" },
                        { m: 0, l: "关闭" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 30
                        text: modelData.l
                        active: page.offMin === modelData.m
                        onClicked: page.applyIdle(page.lockMin, modelData.m)
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                ActionPill {
                    Layout.fillWidth: true
                    text: "立即锁屏"
                    onClicked: {
                        UiState.closeAll()
                        UiState.lockRequested()
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "关闭屏幕"
                    onClicked: {
                        UiState.closeAll()
                        Quickshell.execDetached(["niri", "msg", "action", "power-off-monitors"])
                    }
                }
                ActionPill {
                    Layout.fillWidth: true
                    text: "挂起休眠"
                    onClicked: {
                        UiState.closeAll()
                        Quickshell.execDetached(["systemctl", "suspend"])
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
            wrapMode: Text.WordWrap
        }
    }
}
