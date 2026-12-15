import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Services.Mpris

PanelWindow {
    id: win
    property var modelData

    screen: modelData
    anchors { top: true; left: true; right: true }
    margins { top: Theme.barMargin; left: 10; right: 10 }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight + Theme.barMargin

    color: "transparent"
    WlrLayershell.namespace: "qs-bar"
    WlrLayershell.layer: WlrLayer.Top

    // ---------------- 数据 ----------------
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    readonly property string timeText: Qt.formatDateTime(clock.date, "HH:mm")
    readonly property string weekdayText: {
        var d = clock.date
        return ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][d.getDay()]
    }
    readonly property string dateText: {
        var d = clock.date
        return (d.getMonth() + 1) + "/" + d.getDate() + " " + weekdayText
    }

    // 当前屏聚焦工作区 & 窗口标题
    readonly property var focusedWs: Niri.focusedWorkspace
    readonly property string windowTitle: {
        if (focusedWs && modelData && focusedWs.output === modelData.name && Niri.focusedWindow) {
            var t = Niri.focusedWindow.title || ""
            if (t === "") t = Niri.focusedWindow.app_id || ""
            return t
        }
        return ""
    }

    // 音量
    readonly property var sinkAudio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property real vol: sinkAudio ? Math.max(0, Math.min(1, sinkAudio.volume)) : 0
    readonly property bool volMuted: sinkAudio ? sinkAudio.muted : false
    readonly property string volGlyph: volMuted ? "󰖁" : (vol <= 0.33 ? "󰕿" : (vol <= 0.66 ? "󰖀" : "󰕾"))

    function toggleMute() {
        if (sinkAudio) sinkAudio.muted = !sinkAudio.muted
    }
    function adjustVolume(d) {
        if (sinkAudio) sinkAudio.volume = Math.max(0, Math.min(1, sinkAudio.volume + d))
    }

    // 亮度
    readonly property string brightnessText: Metrics.brightness >= 0 ? Math.round(Metrics.brightness * 100) + "%" : "--"
    function adjustBrightness(d) {
        var cur = Metrics.brightness >= 0 ? Metrics.brightness : 0.5
        Metrics.setBrightness(Math.max(0.05, Math.min(1, cur + d)))
    }

    // 网络
    readonly property bool netConnected: Metrics.netIface !== ""
    readonly property bool netWifi: Metrics.netIface.indexOf("wl") === 0
    readonly property string netLabel: netConnected
        ? (netWifi ? (Metrics.netSsid !== "" ? Metrics.netSsid : "Wi-Fi") : "有线")
        : "离线"
    readonly property string netGlyph: netConnected ? (netWifi ? "" : "") : "󰖪"

    // 电池（优先 UPower，回退 sysfs）
    readonly property var bat: UPower.displayDevice
    readonly property bool batPresent: (bat && bat.isPresent) || Metrics.batPct >= 0
    readonly property int batPct: (bat && bat.isPresent) ? Math.round(bat.percentage * 100) : Math.round(Metrics.batPct)
    readonly property int batState: bat && bat.isPresent ? bat.state : -1
    readonly property bool batCharging: batState === 1 || batState === 5
    readonly property string batGlyph: batCharging ? ""
        : (batPct >= 90 ? "" : (batPct >= 65 ? "" : (batPct >= 40 ? "" : (batPct >= 15 ? "" : ""))))
    readonly property color batColor: batPct <= 15 && !batCharging ? Theme.red : (batCharging ? Theme.accent : Theme.text)
    readonly property string batText: batPresent ? batPct + "%" : ""

    // 媒体
    readonly property var activePlayer: {
        var ps = Mpris.players.values
        if (!ps || ps.length === 0) return null
        for (var i = 0; i < ps.length; i++) {
            if (ps[i].isPlaying) return ps[i]
        }
        return ps[0]
    }
    readonly property string mediaTitle: activePlayer ? (activePlayer.trackTitle || "") : ""
    readonly property bool mediaPlaying: activePlayer ? activePlayer.isPlaying : false
    function toggleMedia() {
        if (activePlayer && activePlayer.canTogglePlaying) activePlayer.togglePlaying()
    }

    // ---------------- 外观 ----------------
    Rectangle {
        id: bg
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.glass
        border.color: Theme.border
        border.width: 1

        // 表面微渐变氛围层
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Theme.radius - 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(166 / 255, 209 / 255, 137 / 255, 0.08) }
                GradientStop { position: 0.45; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.rgba(129 / 255, 200 / 255, 190 / 255, 0.07) }
            }
        }

        // 顶部 1px 玻璃边缘高光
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

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 4

            // ---------- 左区：logo / 工作区 / 窗口标题 ----------
            RowLayout {
                id: leftArea
                spacing: 6
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    Layout.alignment: Qt.AlignVCenter
                    width: 26
                    height: 26
                    radius: Theme.radiusXs
                    color: UiState.controlOpen
                        ? Theme.alpha(Theme.accent, 0.30)
                        : (logoMa.containsMouse ? Theme.alpha(Theme.accent, 0.24) : Theme.alpha(Theme.accent, 0.14))
                    border.color: UiState.controlOpen ? Theme.borderStrong : Theme.alpha(Theme.accent, 0.42)
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: UiState.controlOpen ? Theme.accentHi : Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: logoMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: UiState.toggle("control")
                    }
                }

                WorkspacePills {
                    id: wsPills
                    outputName: win.modelData ? win.modelData.name : ""
                    Layout.alignment: Qt.AlignVCenter
                }

                Rectangle {
                    visible: Settings.showWindowTitle && win.windowTitle !== ""
                    Layout.alignment: Qt.AlignVCenter
                    width: 1
                    height: 14
                    color: Theme.alpha(Theme.accent, 0.28)
                }

                Text {
                    visible: Settings.showWindowTitle && win.windowTitle !== ""
                    text: win.windowTitle
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    // 动态留白，确保窗口标题绝不与屏幕绝对居中的时钟重叠
                    Layout.maximumWidth: Math.max(
                        60,
                        Math.min(260, Math.floor((bg.width - clockPill.width) / 2 - wsPills.implicitWidth - 62))
                    )
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            // 中间弹性占位（把左区与右区推向两侧）
            Item { Layout.fillWidth: true }

            // ---------- 右区 ----------
            RowLayout {
                spacing: 2
                Layout.alignment: Qt.AlignVCenter

                // 媒体（仅在有播放器时显示）
                Item {
                    visible: Settings.showMedia && win.mediaTitle !== ""
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: mediaRow.implicitWidth + 16
                    implicitHeight: 26
                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusXs
                        color: mediaMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                    Row {
                        id: mediaRow
                        anchors.centerIn: parent
                        spacing: 5
                        Text {
                            text: win.mediaPlaying ? "" : ""
                            color: Theme.pink
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: win.mediaTitle
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            width: Math.min(implicitWidth, 120)
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea {
                        id: mediaMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.toggleMedia()
                    }
                }

                IconButton {
                    visible: Settings.showStats
                    glyph: ""
                    label: Math.round(Metrics.cpu) + "%"
                    glyphColor: Theme.purple
                    active: UiState.dashboardOpen
                    useAccentWhenActive: false
                    onClicked: UiState.toggle("dashboard")
                }
                IconButton {
                    visible: Settings.showStats
                    glyph: ""
                    label: (Metrics.memUsed / 1048576).toFixed(1) + "G"
                    glyphColor: Theme.accent
                    active: UiState.dashboardOpen
                    useAccentWhenActive: false
                    onClicked: UiState.toggle("dashboard")
                }

                Rectangle {
                    visible: Settings.showTray && SystemTray.items.values.length > 0
                    Layout.alignment: Qt.AlignVCenter
                    width: 1
                    height: 14
                    color: Theme.alpha(Theme.accent, 0.22)
                }

                TrayRow {
                    visible: Settings.showTray && SystemTray.items.values.length > 0
                    parentWindow: win
                    Layout.alignment: Qt.AlignVCenter
                }

                IconButton {
                    glyph: win.volGlyph
                    label: win.volMuted ? "静音" : Math.round(win.vol * 100) + "%"
                    glyphColor: win.volMuted ? Theme.muted : Theme.blue
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) win.toggleMute()
                        else UiState.toggle("control")
                    }
                    onWheeled: (delta) => win.adjustVolume(delta > 0 ? 0.05 : -0.05)
                }

                IconButton {
                    glyph: "󰃠"
                    label: win.brightnessText
                    glyphColor: Theme.yellow
                    onClicked: UiState.toggle("control")
                    onWheeled: (delta) => win.adjustBrightness(delta > 0 ? 0.05 : -0.05)
                }

                IconButton {
                    glyph: win.netGlyph
                    label: win.netLabel
                    glyphColor: win.netConnected ? Theme.teal : Theme.red
                    labelColor: win.netConnected ? Theme.text : Theme.muted
                    onClicked: UiState.toggle("control")
                }

                IconButton {
                    visible: win.batPresent
                    glyph: win.batGlyph
                    label: win.batText
                    glyphColor: win.batColor
                    onClicked: UiState.toggle("control")
                }

                IconButton {
                    glyph: Notify.dnd ? "󰂛" : ""
                    glyphColor: Notify.dnd ? Theme.orange : (Notify.history.length > 0 ? Theme.accent : Theme.textDim)
                    active: UiState.notifOpen
                    badge: Notify.dnd ? 0 : Notify.history.length
                    onClicked: UiState.toggle("notifs")
                }

                IconButton {
                    glyph: ""
                    glyphColor: Theme.accent
                    active: UiState.settingsOpen
                    onClicked: UiState.toggle("settings")
                }
            }
        }

        // ---------- 绝对居中的时钟胶囊 ----------
        Rectangle {
            id: clockPill
            anchors.centerIn: parent
            width: clockRow.implicitWidth + 24
            height: 28
            radius: 10
            color: UiState.dashboardOpen
                ? Theme.alpha(Theme.accent, 0.16)
                : (clockMa.containsMouse ? Theme.glassHi : Qt.rgba(31 / 255, 39 / 255, 34 / 255, 0.72))
            border.color: UiState.dashboardOpen
                ? Theme.borderStrong
                : (clockMa.containsMouse ? Theme.border : Theme.alpha(Theme.accent, 0.24))
            border.width: 1
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

            Row {
                id: clockRow
                anchors.centerIn: parent
                spacing: 8
                Text {
                    text: ""
                    color: UiState.dashboardOpen ? Theme.accentHi : Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: win.timeText
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    font.letterSpacing: 0.4
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    visible: Settings.showDate && (win.modelData ? win.modelData.width > 1200 : true)
                    text: win.dateText
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            MouseArea {
                id: clockMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: UiState.toggle("dashboard")
            }
        }
    }
}
