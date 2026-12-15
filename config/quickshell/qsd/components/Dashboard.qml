import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.UPower

PanelWindow {
    id: win
    property var screenInfo

    screen: screenInfo
    anchors { top: true; left: true; right: true }
    margins {
        top: Theme.barHeight + Theme.barMargin + 8
        left: Math.max(10, Math.round(((screenInfo ? screenInfo.width : 1920) - 460) / 2))
        right: Math.max(10, Math.round(((screenInfo ? screenInfo.width : 1920) - 460) / 2))
    }
    implicitHeight: mainCol.implicitHeight + 28
    color: "transparent"

    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    visible: UiState.dashboardOpen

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

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property date today: clock.date
    readonly property int year: today.getFullYear()
    readonly property int month: today.getMonth()
    readonly property var calCells: buildCalendar(year, month)

    function weekdayName(d) {
        return ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][d.getDay()]
    }
    readonly property string fullDateText: {
        var d = clock.date
        return d.getFullYear() + "年" + (d.getMonth() + 1) + "月" + d.getDate() + "日 " + weekdayName(d)
    }

    function buildCalendar(y, m) {
        var first = new Date(y, m, 1)
        var startDow = (first.getDay() + 6) % 7  // 周一 = 0
        var daysInMonth = new Date(y, m + 1, 0).getDate()
        var prevDays = new Date(y, m, 0).getDate()
        var cells = []
        var todayDay = win.today.getDate()
        for (var i = 0; i < 42; i++) {
            var dayNum = 0
            var inMonth = true
            if (i < startDow) {
                dayNum = prevDays - startDow + 1 + i
                inMonth = false
            } else if (i >= startDow + daysInMonth) {
                dayNum = i - startDow - daysInMonth + 1
                inMonth = false
            } else {
                dayNum = i - startDow + 1
            }
            cells.push({
                day: dayNum,
                inMonth: inMonth,
                today: inMonth && dayNum === todayDay,
                weekend: (i % 7) >= 5
            })
        }
        return cells
    }

    // ---------------- 媒体 ----------------
    readonly property var player: {
        var ps = Mpris.players.values
        if (!ps || ps.length === 0) return null
        for (var i = 0; i < ps.length; i++) {
            if (ps[i].isPlaying) return ps[i]
        }
        return ps[0]
    }
    readonly property real progress: {
        if (!player || !player.lengthSupported || !(player.length > 0)) return 0
        return Math.max(0, Math.min(1, player.position / player.length))
    }
    function fmtTime(sec) {
        if (!(sec > 0)) return "0:00"
        var s = Math.floor(sec)
        var m = Math.floor(s / 60)
        return m + ":" + (s % 60 < 10 ? "0" : "") + (s % 60)
    }

    // ---------------- 电池 ----------------
    readonly property var bat: UPower.displayDevice
    readonly property bool batPresent: (bat && bat.isPresent) || Metrics.batPct >= 0
    readonly property real batPct: (bat && bat.isPresent) ? bat.percentage * 100 : Metrics.batPct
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
        if (h < 0) return ""
        var hh = Math.floor(h)
        var mm = Math.round((h - hh) * 60)
        return hh + " 小时 " + mm + " 分"
    }

    function fmtRate(n) {
        if (!n || n < 1) return "0 B/s"
        if (n >= 1048576) return (n / 1048576).toFixed(1) + " MB/s"
        if (n >= 1024) return (n / 1024).toFixed(0) + " KB/s"
        return Math.round(n) + " B/s"
    }
    function fmtWh(v) {
        if (!(v > 0)) return "--"
        return v.toFixed(1) + " Wh"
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
        transformOrigin: Item.Top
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

            // ================= 时钟 + 天气 =================
            Card {
                Layout.fillWidth: true
                pad: 14
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    ColumnLayout {
                        spacing: 0
                        Text {
                            text: Qt.formatDateTime(clock.date, "HH:mm")
                            color: Theme.text
                            font.family: Theme.fontMono
                            font.pixelSize: 40
                            font.weight: Font.Bold
                        }
                        Text {
                            text: win.fullDateText
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }
                    }

                    Item { Layout.fillWidth: true }

                    ColumnLayout {
                        spacing: 2
                        RowLayout {
                            Layout.alignment: Qt.AlignRight
                            spacing: 6
                            Text {
                                text: Metrics.weatherOk ? Metrics.weatherIcon : ""
                                color: Theme.yellow
                                font.family: Metrics.weatherOk ? Theme.fontEmoji : Theme.fontMono
                                font.pixelSize: 24
                            }
                            Text {
                                text: Metrics.weatherOk ? Metrics.weatherTemp : "--"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 24
                                font.weight: Font.DemiBold
                            }
                        }
                        Text {
                            text: Metrics.weatherOk
                                ? (Metrics.weatherCity + " · 体感 " + Metrics.weatherFeels)
                                : (Metrics.weatherError !== "" ? Metrics.weatherError : "天气加载中…")
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            elide: Text.ElideRight
                            Layout.maximumWidth: 230
                            Layout.alignment: Qt.AlignRight
                        }
                        Text {
                            visible: Metrics.weatherOk
                            text: "湿度 " + Metrics.weatherHumidity + " · 风 " + Metrics.weatherWind
                                + (Metrics.weatherUpdated !== "" ? " · " + Metrics.weatherUpdated : "")
                            color: Theme.muted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            elide: Text.ElideRight
                            Layout.maximumWidth: 230
                            Layout.alignment: Qt.AlignRight
                        }
                    }
                }
            }

            // ================= 日历 =================
            Card {
                Layout.fillWidth: true
                pad: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: win.year + "年" + (win.month + 1) + "月"
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "今天 " + (win.month + 1) + "/" + win.today.getDate()
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                }

                Row {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 4
                    Repeater {
                        model: ["一", "二", "三", "四", "五", "六", "日"]
                        delegate: Text {
                            required property var modelData
                            required property int index
                            width: 50
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            color: index >= 5 ? Theme.teal : Theme.muted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }
                    }
                }

                Grid {
                    Layout.alignment: Qt.AlignHCenter
                    columns: 7
                    spacing: 4
                    Repeater {
                        model: win.calCells
                        delegate: Rectangle {
                            required property var modelData
                            width: 50
                            height: 26
                            radius: 8
                            color: modelData.today
                                ? Theme.accent
                                : (modelData.weekend && modelData.inMonth ? Theme.alpha(Theme.teal, 0.10) : "transparent")
                            Text {
                                anchors.centerIn: parent
                                text: modelData.day
                                color: modelData.today
                                    ? Theme.ink
                                    : (modelData.inMonth
                                        ? (modelData.weekend ? Theme.teal : Theme.textDim)
                                        : Theme.alpha(Theme.muted, 0.45))
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                font.weight: modelData.today ? Font.Bold : Font.Normal
                            }
                        }
                    }
                }
            }

            // ================= 系统状态 =================
            Card {
                Layout.fillWidth: true
                pad: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "系统状态"
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "实时"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                }

                StatBar {
                    glyph: ""
                    label: "CPU"
                    fraction: Metrics.cpu / 100
                    color: Theme.purple
                    valueText: Math.round(Metrics.cpu) + "%"
                        + (Metrics.cpuTemp >= 0 ? " · " + Math.round(Metrics.cpuTemp) + "°C" : "")
                }
                StatBar {
                    glyph: ""
                    label: "内存"
                    fraction: Metrics.memPct / 100
                    color: Theme.accent
                    valueText: (Metrics.memUsed / 1048576).toFixed(1) + " / "
                        + (Metrics.memTotal / 1048576).toFixed(1) + " GiB · " + Metrics.memPct + "%"
                }
                StatBar {
                    visible: Metrics.gpuUtil >= 0
                    glyph: ""
                    label: "GPU"
                    fraction: Metrics.gpuUtil / 100
                    color: Theme.teal
                    valueText: Math.round(Metrics.gpuUtil) + "%"
                        + (Metrics.gpuTemp >= 0 ? " · " + Math.round(Metrics.gpuTemp) + "°C" : "")
                        + (Metrics.gpuMemTotal > 0 ? " · " + (Metrics.gpuMemUsed / 1024).toFixed(1) + "/" + (Metrics.gpuMemTotal / 1024).toFixed(1) + " GiB" : "")
                }
                StatBar {
                    glyph: ""
                    label: "磁盘 /home"
                    fraction: Metrics.diskPct / 100
                    color: Theme.yellow
                    valueText: (Metrics.diskUsed / 1048576).toFixed(1) + " / "
                        + (Metrics.diskTotal / 1048576).toFixed(1) + " GiB · " + Metrics.diskPct + "%"
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Text {
                        text: ""
                        color: Theme.teal
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                    Text {
                        text: win.fmtRate(Metrics.netRxRate)
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                    Item { width: 6 }
                    Text {
                        text: ""
                        color: Theme.orange
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                    Text {
                        text: win.fmtRate(Metrics.netTxRate)
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        visible: Metrics.fan1 >= 0
                        text: "风扇 " + Math.round(Metrics.fan1) + "/" + Math.round(Metrics.fan2) + " RPM"
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                    Text {
                        text: Metrics.netIface !== "" ? Metrics.netIface : "离线"
                        color: Metrics.netIface !== "" ? Theme.teal : Theme.red
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                }

                StatBar {
                    visible: win.batPresent
                    glyph: ""
                    label: "电池"
                    fraction: win.batPct / 100
                    color: win.batPct <= 15 ? Theme.red : Theme.accent
                    extra: (win.bat && win.bat.healthSupported) ? "健康 " + Math.round(win.bat.healthPercentage <= 1 ? win.bat.healthPercentage * 100 : win.bat.healthPercentage) + "%" : ""
                    valueText: Math.round(win.batPct) + "% · " + win.batStateText
                        + (win.batTimeText !== "" ? " · 剩余 " + win.batTimeText : "")
                }
                RowLayout {
                    visible: win.batPresent && win.bat
                    Layout.fillWidth: true
                    spacing: 12
                    Text {
                        text: "电池容量 " + win.fmtWh(win.bat ? win.bat.energyCapacity : 0)
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                    Text {
                        visible: win.bat ? win.bat.model !== "" : false
                        text: win.bat ? win.bat.model : ""
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // ================= 媒体播放 =================
            Card {
                visible: win.player !== null
                Layout.fillWidth: true
                pad: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        width: 68
                        height: 68
                        radius: 10
                        color: Theme.alpha(Theme.accent, 0.12)
                        border.color: Theme.borderSoft
                        border.width: 1
                        clip: true
                        Image {
                            id: art
                            anchors.fill: parent
                            source: win.player && win.player.trackArtUrl ? win.player.trackArtUrl : ""
                            sourceSize.width: 136
                            sourceSize.height: 136
                            fillMode: Image.PreserveAspectCrop
                            visible: status === Image.Ready
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !art.visible
                            text: ""
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: 24
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: win.player ? (win.player.trackTitle !== "" ? win.player.trackTitle : "未知标题") : ""
                            color: Theme.text
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: win.player ? (win.player.trackArtist !== "" ? win.player.trackArtist : (win.player.identity || "未知艺术家")) : ""
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            visible: win.player ? win.player.trackAlbum !== "" : false
                            text: win.player ? win.player.trackAlbum : ""
                            color: Theme.muted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Text {
                        text: win.player ? win.fmtTime(win.player.position) : "0:00"
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        height: 5
                        radius: 2.5
                        color: Theme.alpha(Theme.text, 0.10)
                        Rectangle {
                            width: parent.width * win.progress
                            height: parent.height
                            radius: 2.5
                            color: Theme.accent
                        }
                    }
                    Text {
                        text: win.player && win.player.lengthSupported ? win.fmtTime(win.player.length) : "--:--"
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Item { Layout.fillWidth: true }
                    Item {
                        visible: win.player ? win.player.canGoPrevious : false
                        implicitWidth: 34
                        implicitHeight: 28
                        Rectangle { anchors.fill: parent; radius: 8; color: prevMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : "transparent" }
                        Text { anchors.centerIn: parent; text: ""; color: Theme.textDim; font.family: Theme.fontMono; font.pixelSize: 13 }
                        MouseArea { id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (win.player) win.player.previous() }
                    }
                    Item {
                        implicitWidth: 42
                        implicitHeight: 32
                        Rectangle { anchors.fill: parent; radius: 10; color: Theme.accent; opacity: playMa.pressed ? 0.8 : 1.0 }
                        Text {
                            anchors.centerIn: parent
                            text: win.player && win.player.isPlaying ? "" : ""
                            color: Theme.ink
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }
                        MouseArea { id: playMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (win.player && win.player.canTogglePlaying) win.player.togglePlaying() }
                    }
                    Item {
                        visible: win.player ? win.player.canGoNext : false
                        implicitWidth: 34
                        implicitHeight: 28
                        Rectangle { anchors.fill: parent; radius: 8; color: nextMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : "transparent" }
                        Text { anchors.centerIn: parent; text: ""; color: Theme.textDim; font.family: Theme.fontMono; font.pixelSize: 13 }
                        MouseArea { id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (win.player) win.player.next() }
                    }
                    Item { Layout.fillWidth: true }
                }
            }
        }
    }
}
