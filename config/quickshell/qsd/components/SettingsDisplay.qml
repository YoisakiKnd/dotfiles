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

    property var allOutputs: []
    property string selectedName: ""
    property var selectedObj: null
    property bool nightActive: false
    property string feedback: ""

    readonly property var modes: {
        if (!selectedObj || !selectedObj.modes) return []
        var seen = {}
        var out = []
        for (var i = 0; i < selectedObj.modes.length; i++) {
            var m = selectedObj.modes[i]
            if (m.width < 1280) continue
            var hz = Math.round(m.refresh_rate / 1000)
            var key = m.width + "x" + m.height + "@" + hz
            if (seen[key]) continue
            seen[key] = true
            out.push(m)
        }
        return out.slice(0, 6)
    }
    readonly property var currentMode: {
        if (!selectedObj || !selectedObj.modes) return null
        var idx = selectedObj.current_mode
        return (idx !== null && idx !== undefined && selectedObj.modes[idx]) ? selectedObj.modes[idx] : null
    }
    readonly property bool outputEnabled: selectedObj && selectedObj.logical !== null && selectedObj.logical !== undefined
    readonly property real displayScale: (selectedObj && selectedObj.logical && selectedObj.logical.scale) ? selectedObj.logical.scale : 1.0
    readonly property string displayTransform: (selectedObj && selectedObj.logical && selectedObj.logical.transform)
        ? String(selectedObj.logical.transform).toLowerCase()
        : "normal"

    function refresh() {
        outputProc.exec(["niri", "msg", "--json", "outputs"])
        nightProc.exec(["sh", Quickshell.shellDir + "/scripts/power-tools.sh", "info"])
    }
    function consumeOutputs(text) {
        var o
        try { o = JSON.parse((text || "").trim() || "{}") } catch (e) { return }
        var names = Object.keys(o)
        names.sort(function(a, b) {
            if (a === "eDP-2") return -1
            if (b === "eDP-2") return 1
            return a < b ? -1 : 1
        })
        var list = []
        for (var i = 0; i < names.length; i++) list.push(o[names[i]])
        page.allOutputs = list
        if (list.length === 0) {
            page.selectedName = ""
            page.selectedObj = null
            return
        }
        var found = null
        for (var j = 0; j < list.length; j++) {
            if (list[j].name === page.selectedName) { found = list[j]; break }
        }
        if (!found) found = list[0]
        page.selectedName = found.name
        page.selectedObj = found
    }
    function selectOutput(name) {
        page.selectedName = name
        for (var i = 0; i < page.allOutputs.length; i++) {
            if (page.allOutputs[i].name === name) {
                page.selectedObj = page.allOutputs[i]
                break
            }
        }
    }
    function isCurrentMode(m) {
        if (!page.currentMode || !m) return false
        return page.currentMode.width === m.width
            && page.currentMode.height === m.height
            && Math.round(page.currentMode.refresh_rate / 1000) === Math.round(m.refresh_rate / 1000)
    }
    function runOutput(args, msg) {
        if (page.selectedName === "") return
        Quickshell.execDetached(["niri", "msg", "output", page.selectedName].concat(args))
        page.feedback = msg
        refreshTimer.restart()
    }
    function setNightLight(on, temp) {
        page.nightActive = on
        var t = temp || Settings.nightLightTemp
        Settings.nightLightTemp = t
        Quickshell.execDetached(["sh", Quickshell.shellDir + "/scripts/power-tools.sh", "night", on ? "on" : "off", String(t)])
        page.feedback = on ? ("护眼夜间模式已开启（" + t + "K）") : "护眼夜间模式已关闭"
    }

    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: if (visible) refresh()

    property Process outputProc: Process {
        id: outputProc
        command: ["niri", "msg", "--json", "outputs"]
        stdout: StdioCollector { onStreamFinished: page.consumeOutputs(this.text) }
    }
    property Process nightProc: Process {
        id: nightProc
        command: ["sh", Quickshell.shellDir + "/scripts/power-tools.sh", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = (this.text || "").split("\n")
                for (var i = 0; i < lines.length; i++) {
                    if (lines[i].indexOf("night=") === 0) page.nightActive = lines[i].trim() === "night=1"
                }
            }
        }
    }
    Timer {
        id: refreshTimer
        interval: 650
        onTriggered: page.refresh()
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 亮度与护眼夜间模式 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            Text {
                text: "亮度与护眼色温"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "󰃠"
                    color: Theme.yellow
                    font.family: Theme.fontMono
                    font.pixelSize: 16
                    Layout.preferredWidth: 24
                    horizontalAlignment: Text.AlignHCenter
                }
                Slider {
                    Layout.fillWidth: true
                    value: Metrics.brightness >= 0 ? Metrics.brightness : 0.5
                    fillColor: Theme.yellow
                    onMoved: (v) => Metrics.setBrightness(Math.max(0.05, v))
                }
                Text {
                    text: Metrics.brightness >= 0 ? Math.round(Metrics.brightness * 100) + "%" : "--"
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    Layout.preferredWidth: 44
                    horizontalAlignment: Text.AlignRight
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            ToggleRow {
                Layout.fillWidth: true
                label: "护眼夜间模式（wlsunset 暖色温）"
                checked: page.nightActive
                onToggled: (v) => page.setNightLight(v, Settings.nightLightTemp)
            }

            RowLayout {
                visible: page.nightActive
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "色温"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                }
                Item { Layout.fillWidth: true }
                Repeater {
                    model: [
                        { t: 4500, l: "微暖 4500K" },
                        { t: 4000, l: "护眼 4000K" },
                        { t: 3500, l: "深暖 3500K" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        width: 96; height: 28
                        text: modelData.l
                        active: Settings.nightLightTemp === modelData.t
                        onClicked: page.setNightLight(true, modelData.t)
                    }
                }
            }
        }

        // ---------- 多显示器选择 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    text: "多显示器管理（已连接 " + page.allOutputs.length + " 块）"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                ActionPill {
                    width: 64; height: 26; text: "刷新"
                    onClicked: page.refresh()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: page.allOutputs
                    delegate: Rectangle {
                        id: outCard
                        required property var modelData
                        readonly property bool sel: page.selectedName === modelData.name
                        readonly property bool isOn: modelData.logical !== null && modelData.logical !== undefined

                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        radius: 10
                        color: sel ? Theme.alpha(Theme.accent, 0.16) : (outMa.containsMouse ? Theme.alpha(Theme.text, 0.08) : Theme.alpha(Theme.text, 0.03))
                        border.width: sel ? 1.5 : 1
                        border.color: sel ? Theme.accent : Theme.borderSoft

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: outCard.modelData.name
                                    color: outCard.sel ? Theme.accentHi : Theme.text
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: outCard.isOn ? "● 已启用" : "○ 已关闭"
                                    color: outCard.isOn ? Theme.accent : Theme.muted
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                }
                            }
                            Text {
                                Layout.fillWidth: true
                                text: outCard.modelData.model || "未知设备"
                                color: Theme.muted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }
                        }
                        MouseArea {
                            id: outMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.selectOutput(outCard.modelData.name)
                        }
                    }
                }
            }

            // 外接屏一键开关（避免采集卡等副屏吸走光标）
            RowLayout {
                visible: page.selectedName !== "" && page.selectedName !== "eDP-2"
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    text: "启用输出 " + page.selectedName + "（不用采集卡时可关闭防光标滑出）"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
                Switch {
                    checked: page.outputEnabled
                    onToggled: (v) => page.runOutput([v ? "on" : "off"], page.selectedName + (v ? " 已开启" : " 已关闭"))
                }
            }
        }

        // ---------- 当前选中屏幕的参数 ----------
        Card {
            visible: page.selectedObj !== null && page.outputEnabled
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            Text {
                text: page.selectedName + " 分辨率、缩放与旋转"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 6
                rowSpacing: 6
                Repeater {
                    model: page.modes
                    delegate: ActionPill {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 30
                        text: modelData.width + "×" + modelData.height + " @ " + Math.round(modelData.refresh_rate / 1000) + " Hz"
                        active: page.isCurrentMode(modelData)
                        onClicked: page.runOutput(
                            ["mode", modelData.width + "x" + modelData.height + "@" + (modelData.refresh_rate / 1000).toFixed(3)],
                            page.selectedName + " 模式已切换"
                        )
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "缩放"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    Layout.preferredWidth: 42
                }
                Repeater {
                    model: [1.0, 1.25, 1.5, 1.75, 2.0]
                    delegate: ActionPill {
                        required property real modelData
                        Layout.fillWidth: true
                        height: 30
                        text: modelData + "×"
                        active: Math.abs(page.displayScale - modelData) < 0.01
                        onClicked: page.runOutput(["scale", String(modelData)], page.selectedName + " 缩放已设为 " + modelData + "×")
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "方向"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    Layout.preferredWidth: 42
                }
                Repeater {
                    model: [
                        { v: "normal", l: "正常" },
                        { v: "90", l: "90°" },
                        { v: "180", l: "180°" },
                        { v: "270", l: "270°" }
                    ]
                    delegate: ActionPill {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 30
                        text: modelData.l
                        active: page.displayTransform === modelData.v
                        onClicked: page.runOutput(["transform", modelData.v], page.selectedName + " 旋转已设为 " + modelData.l)
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: page.feedback !== "" ? page.feedback : "多屏参数即时生效；护眼夜间模式基于 wlsunset。"
            color: page.feedback !== "" ? Theme.accent : Theme.muted
            font.family: Theme.fontMono
            font.pixelSize: 10
            wrapMode: Text.WordWrap
        }
    }
}
