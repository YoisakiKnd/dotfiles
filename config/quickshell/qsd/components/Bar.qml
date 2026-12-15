import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Services.Mpris

// 三岛悬浮毛玻璃胶囊顶栏：左岛（控制中心/工作区/标题） · 中岛（时钟/日期/天气） · 右岛（状态/托盘/设置）
Scope {
    id: barScope
    property var modelData

    readonly property int screenW: modelData ? modelData.width : 1706

    // ---------------- 共享数据 ----------------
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

    // ================= 左岛：控制中心 / 工作区 / 窗口标题 =================
    PanelWindow {
        id: leftWin
        screen: barScope.modelData
        anchors { top: true; left: true }
        margins { top: Theme.barMargin; left: 10 }
        implicitWidth: Math.max(84, leftRow.implicitWidth + 16)
        implicitHeight: Theme.barHeight
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"
        WlrLayershell.layer: WlrLayer.Top

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius
            color: Theme.glass
            border.color: Theme.border
            border.width: 1

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 16
                anchors.rightMargin: 16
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
                id: leftRow
                anchors.centerIn: parent
                spacing: 6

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
                    outputName: barScope.modelData ? barScope.modelData.name : ""
                    Layout.alignment: Qt.AlignVCenter
                }

                Rectangle {
                    visible: Settings.showWindowTitle && barScope.windowTitle !== ""
                    Layout.alignment: Qt.AlignVCenter
                    width: 1
                    height: 14
                    color: Theme.alpha(Theme.accent, 0.28)
                }

                Text {
                    visible: Settings.showWindowTitle && barScope.windowTitle !== ""
                    text: barScope.windowTitle
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Layout.maximumWidth: Math.max(90, Math.min(260, Math.floor(barScope.screenW * 0.16)))
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }
    }

    // ================= 中岛：时钟 / 日期 / 天气（预留顶部 exclusiveZone）=================
    PanelWindow {
        id: centerWin
        screen: barScope.modelData
        anchors { top: true }
        margins { top: Theme.barMargin }
        implicitWidth: centerRow.implicitWidth + 28
        implicitHeight: Theme.barHeight
        exclusiveZone: Theme.barHeight
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"
        WlrLayershell.layer: WlrLayer.Top

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius
            color: UiState.dashboardOpen
                ? Theme.alpha(Theme.accent, 0.18)
                : (clockMa.containsMouse ? Theme.glassHi : Theme.glass)
            border.color: UiState.dashboardOpen
                ? Theme.borderStrong
                : (clockMa.containsMouse ? Theme.border : Theme.border)
            border.width: 1
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                anchors.topMargin: 1
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: Theme.glassSheen }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            Row {
                id: centerRow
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
                    text: barScope.timeText
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    font.letterSpacing: 0.4
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    visible: Settings.showDate && barScope.screenW > 1100
                    text: barScope.dateText
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }
                Rectangle {
                    visible: Settings.weatherEnabled && Metrics.weatherOk && barScope.screenW > 1200
                    width: 1
                    height: 12
                    color: Theme.alpha(Theme.accent, 0.28)
                    anchors.verticalCenter: parent.verticalCenter
                }
                Row {
                    visible: Settings.weatherEnabled && Metrics.weatherOk && barScope.screenW > 1200
                    spacing: 4
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        text: Metrics.weatherIcon
                        font.family: Theme.fontEmoji
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: Metrics.weatherTemp
                        color: Theme.accentHi
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        anchors.verticalCenter: parent.verticalCenter
                    }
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

    // ================= 右岛：媒体 / 监控 / 托盘 / 快捷状态 / 设置 =================
    PanelWindow {
        id: rightWin
        screen: barScope.modelData
        anchors { top: true; right: true }
        margins { top: Theme.barMargin; right: 10 }
        implicitWidth: Math.max(180, rightRow.implicitWidth + 16)
        implicitHeight: Theme.barHeight
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"
        WlrLayershell.layer: WlrLayer.Top

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius
            color: Theme.glass
            border.color: Theme.border
            border.width: 1

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 16
                anchors.rightMargin: 16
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
                id: rightRow
                anchors.centerIn: parent
                spacing: 2

                // 媒体（仅在有播放器时显示）
                Item {
                    visible: Settings.showMedia && barScope.mediaTitle !== ""
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: mediaRow.implicitWidth + 14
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
                            text: barScope.mediaPlaying ? "" : ""
                            color: Theme.pink
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: barScope.mediaTitle
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            width: Math.min(implicitWidth, 110)
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea {
                        id: mediaMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barScope.toggleMedia()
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
                    parentWindow: rightWin
                    Layout.alignment: Qt.AlignVCenter
                }

                IconButton {
                    glyph: barScope.volGlyph
                    label: barScope.volMuted ? "静音" : Math.round(barScope.vol * 100) + "%"
                    glyphColor: barScope.volMuted ? Theme.muted : Theme.blue
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) barScope.toggleMute()
                        else UiState.toggle("control")
                    }
                    onWheeled: (delta) => barScope.adjustVolume(delta > 0 ? 0.05 : -0.05)
                }

                IconButton {
                    glyph: "󰃠"
                    label: barScope.brightnessText
                    glyphColor: Theme.yellow
                    onClicked: UiState.toggle("control")
                    onWheeled: (delta) => barScope.adjustBrightness(delta > 0 ? 0.05 : -0.05)
                }

                IconButton {
                    glyph: barScope.netGlyph
                    label: barScope.netLabel
                    glyphColor: barScope.netConnected ? Theme.teal : Theme.red
                    labelColor: barScope.netConnected ? Theme.text : Theme.muted
                    onClicked: UiState.toggle("control")
                }

                IconButton {
                    visible: barScope.batPresent
                    glyph: barScope.batGlyph
                    label: barScope.batText
                    glyphColor: barScope.batColor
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
    }
}
