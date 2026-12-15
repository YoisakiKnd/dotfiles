import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.UPower

PanelWindow {
    id: win
    property var screenInfo

    screen: screenInfo
    anchors { top: true; left: true }
    margins { top: Theme.barHeight + Theme.barMargin + 8; left: 10 }
    implicitWidth: Theme.panelWidth
    implicitHeight: mainCol.implicitHeight + 28
    color: "transparent"

    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    visible: UiState.controlOpen

    // ---------------- 数据：音频 ----------------
    readonly property var sinkAudio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property var sourceAudio: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.audio : null
    readonly property real vol: sinkAudio ? Math.max(0, Math.min(1, sinkAudio.volume)) : 0
    readonly property bool volMuted: sinkAudio ? sinkAudio.muted : false
    readonly property real micVol: sourceAudio ? Math.max(0, Math.min(1, sourceAudio.volume)) : 0
    readonly property bool micMuted: sourceAudio ? sourceAudio.muted : false
    readonly property string volGlyph: volMuted ? "󰖁" : (vol <= 0.33 ? "󰕿" : (vol <= 0.66 ? "󰖀" : "󰕾"))

    // ---------------- 数据：Wi-Fi ----------------
    readonly property var wifiDevice: {
        var ds = Networking.devices.values
        for (var i = 0; i < ds.length; i++) {
            if (ds[i].networks !== undefined && ds[i].networks !== null) return ds[i]
        }
        return null
    }
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property var wifiNets: {
        if (!wifiDevice || !wifiDevice.networks) return []
        var arr = wifiDevice.networks.values.slice(0)
        arr = arr.filter(function(n) { return n && n.name && n.name.length > 0 })
        arr.sort(function(a, b) {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            var ak = a.known ? 1 : 0, bk = b.known ? 1 : 0
            if (ak !== bk) return bk - ak
            return b.signalStrength - a.signalStrength
        })
        return arr.slice(0, 5)
    }
    property var wifiPrompt: null
    property string wifiPassword: ""
    property string wifiMsg: ""

    // ---------------- 数据：蓝牙 ----------------
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btAvailable: btAdapter !== null && btAdapter !== undefined
    readonly property bool btEnabled: btAvailable ? btAdapter.enabled : false
    readonly property var btDevices: {
        if (!btAdapter || !btAdapter.devices) return []
        var arr = btAdapter.devices.values.slice(0)
        arr = arr.filter(function(d) { return d && d.name && d.name.length > 0 && (d.paired || d.bonded || d.connected) })
        arr.sort(function(a, b) { return (b.connected ? 1 : 0) - (a.connected ? 1 : 0) })
        return arr.slice(0, 3)
    }
    readonly property int btConnectedCount: {
        var n = 0
        var arr = btDevices
        for (var i = 0; i < arr.length; i++) if (arr[i].connected) n++
        return n
    }

    // ---------------- 数据：功耗配置 ----------------
    readonly property bool ppAvailable: Metrics.ppAvailable
    readonly property string ppLabel: {
        if (!ppAvailable) return "未启用"
        var p = PowerProfiles.profile
        if (p === PowerProfile.Performance) return "性能"
        if (p === PowerProfile.Balanced) return "均衡"
        return "节能"
    }
    function cycleProfile() {
        if (!ppAvailable) return
        var p = PowerProfiles.profile
        if (p === PowerProfile.Performance) PowerProfiles.profile = PowerProfile.Balanced
        else if (p === PowerProfile.Balanced) PowerProfiles.profile = PowerProfile.PowerSaver
        else PowerProfiles.profile = PowerProfile.Balanced
    }

    // ---------------- 状态 ----------------
    property string pendingAction: ""

    function connectWifi(n) {
        if (!n) return
        if (n.known) {
            n.connect()
            win.wifiMsg = "正在连接 " + n.name + "…"
            return
        }
        if (n.security === WifiSecurityType.Open) {
            n.connect()
            win.wifiMsg = "正在连接 " + n.name + "…"
            return
        }
        win.wifiPrompt = n
        win.wifiPassword = ""
        pwTimer.restart()
    }
    function submitWifi() {
        if (!win.wifiPrompt) return
        var ssid = win.wifiPrompt.name
        var pw = win.wifiPassword
        win.wifiPrompt = null
        win.wifiPassword = ""
        Quickshell.execDetached(["nmcli", "device", "wifi", "connect", ssid, "password", pw])
        win.wifiMsg = "正在连接 " + ssid + "…"
    }
    function cancelWifiPrompt() {
        win.wifiPrompt = null
        win.wifiPassword = ""
        if (pwInput) pwInput.text = ""
    }
    function toggleBtDevice(d) {
        if (!d) return
        if (d.connected) d.disconnect()
        else d.connect()
    }
    function signalPct(s) {
        return Math.round(s <= 1 ? s * 100 : s)
    }
    function signalGlyph(s) {
        var p = signalPct(s)
        if (p >= 75) return "󰤨"
        if (p >= 50) return "󰤥"
        if (p >= 25) return "󰤢"
        return "󰤟"
    }
    function requestPower(action) {
        if (action === "lock" || action === "suspend") {
            doPower(action)
            return
        }
        if (win.pendingAction === action) {
            win.pendingAction = ""
            pendingTimer.stop()
            doPower(action)
            return
        }
        win.pendingAction = action
        pendingTimer.restart()
    }
    function doPower(action) {
        if (action === "lock") {
            UiState.closeAll()
            UiState.lockRequested()
        } else if (action === "suspend") {
            UiState.closeAll()
            Quickshell.execDetached(["systemctl", "suspend"])
        } else if (action === "logout") {
            UiState.closeAll()
            Quickshell.execDetached(["niri", "msg", "action", "quit", "--skip-confirmation"])
        } else if (action === "reboot") {
            Quickshell.execDetached(["systemctl", "reboot"])
        } else if (action === "poweroff") {
            Quickshell.execDetached(["systemctl", "poweroff"])
        }
    }

    property bool shown: false
    function startOpen() {
        shown = false
        openTimer.restart()
        if (win.wifiDevice && win.wifiEnabled) {
            win.wifiDevice.scannerEnabled = true
            scanTimer.restart()
        }
    }
    function stopOpen() {
        shown = false
        scanTimer.stop()
        if (win.wifiDevice) win.wifiDevice.scannerEnabled = false
        win.wifiPrompt = null
        win.wifiPassword = ""
        win.wifiMsg = ""
        win.pendingAction = ""
        pendingTimer.stop()
    }

    onVisibleChanged: {
        if (visible) startOpen()
        else stopOpen()
    }
    Component.onCompleted: {
        if (visible) startOpen()
    }
    Component.onDestruction: stopOpen()

    Timer {
        id: openTimer
        interval: 20
        onTriggered: {
            win.shown = true
            card.forceActiveFocus()
        }
    }
    Timer {
        id: scanTimer
        interval: 6000
        repeat: true
        onTriggered: {
            if (win.visible && win.wifiDevice && win.wifiEnabled) win.wifiDevice.scannerEnabled = true
        }
    }
    function refreshWifi() {
        if (!win.wifiDevice) return
        win.wifiDevice.scannerEnabled = false
        win.wifiDevice.scannerEnabled = true
    }
    Timer {
        id: pwTimer
        interval: 80
        onTriggered: if (pwInput) pwInput.forceActiveFocus()
    }
    Timer {
        id: pendingTimer
        interval: 2800
        onTriggered: win.pendingAction = ""
    }

    // ---------------- 外观 ----------------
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
        transformOrigin: Item.TopLeft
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
            // 注意：implicitHeight 由内容决定，anchors.fill 的实际高度跟随窗口

            // ----- 标题栏 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "控制中心"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                    font.weight: Font.Bold
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: Qt.formatDateTime(clock.date, "MM-dd HH:mm")
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                }
                Rectangle {
                    width: 26
                    height: 26
                    radius: 8
                    color: closeMa.containsMouse ? Theme.alpha(Theme.text, 0.12) : "transparent"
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

            // ----- 快捷开关 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Tile {
                    Layout.fillWidth: true
                    glyph: ""
                    title: "Wi-Fi"
                    subtitle: win.wifiEnabled
                        ? ((Metrics.netWifi && Metrics.netSsid !== "") ? Metrics.netSsid : "已开启")
                        : "已关闭"
                    active: win.wifiEnabled
                    tint: Theme.accent
                    onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                }
                Tile {
                    visible: win.btAvailable
                    Layout.fillWidth: true
                    glyph: ""
                    title: "蓝牙"
                    subtitle: win.btEnabled
                        ? (win.btConnectedCount > 0 ? win.btConnectedCount + " 个设备已连接" : "已开启")
                        : "已关闭"
                    active: win.btEnabled
                    tint: Theme.blue
                    onClicked: if (win.btAdapter) win.btAdapter.enabled = !win.btAdapter.enabled
                }
                Tile {
                    Layout.fillWidth: true
                    glyph: ""
                    title: "勿扰"
                    subtitle: Notify.dnd ? "已开启" : "已关闭"
                    active: Notify.dnd
                    tint: Theme.orange
                    onClicked: Notify.dnd = !Notify.dnd
                }
                Tile {
                    visible: win.ppAvailable
                    Layout.fillWidth: true
                    glyph: "󰓅"
                    title: "性能模式"
                    subtitle: win.ppLabel
                    active: win.ppAvailable && PowerProfiles.profile !== PowerProfile.PowerSaver
                    tint: Theme.purple
                    onClicked: win.cycleProfile()
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            // ----- 滑块：音量 / 麦克风 / 亮度 -----
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: win.volGlyph
                        color: win.volMuted ? Theme.muted : Theme.blue
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                        Layout.preferredWidth: 22
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Slider {
                        Layout.fillWidth: true
                        value: win.vol
                        fillColor: Theme.blue
                        onMoved: (v) => { if (win.sinkAudio) win.sinkAudio.volume = v }
                    }
                    Text {
                        text: win.volMuted ? "静音" : Math.round(win.vol * 100) + "%"
                        color: win.volMuted ? Theme.muted : Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        Layout.preferredWidth: 44
                        horizontalAlignment: Text.AlignRight
                    }
                    Item {
                        width: 26
                        height: 26
                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: muteMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : "transparent"
                        }
                        Text {
                            anchors.centerIn: parent
                            text: win.volMuted ? "󰖁" : "󰕾"
                            color: win.volMuted ? Theme.red : Theme.blue
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }
                        MouseArea {
                            id: muteMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (win.sinkAudio) win.sinkAudio.muted = !win.sinkAudio.muted
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: ""
                        color: win.micMuted ? Theme.muted : Theme.teal
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        Layout.preferredWidth: 22
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Slider {
                        Layout.fillWidth: true
                        value: win.micVol
                        fillColor: Theme.teal
                        onMoved: (v) => { if (win.sourceAudio) win.sourceAudio.volume = v }
                    }
                    Text {
                        text: win.micMuted ? "静音" : Math.round(win.micVol * 100) + "%"
                        color: win.micMuted ? Theme.muted : Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        Layout.preferredWidth: 44
                        horizontalAlignment: Text.AlignRight
                    }
                    Item {
                        width: 26
                        height: 26
                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: micMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : "transparent"
                        }
                        Text {
                            anchors.centerIn: parent
                            text: win.micMuted ? "" : ""
                            color: win.micMuted ? Theme.red : Theme.teal
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }
                        MouseArea {
                            id: micMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (win.sourceAudio) win.sourceAudio.muted = !win.sourceAudio.muted
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "󰃠"
                        color: Theme.yellow
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                        Layout.preferredWidth: 22
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Slider {
                        Layout.fillWidth: true
                        value: Metrics.brightness >= 0 ? Metrics.brightness : 0
                        fillColor: Theme.yellow
                        onMoved: (v) => Metrics.setBrightness(v)
                    }
                    Text {
                        text: Metrics.brightness >= 0 ? Math.round(Metrics.brightness * 100) + "%" : "--"
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        Layout.preferredWidth: 44
                        horizontalAlignment: Text.AlignRight
                    }
                    Item { width: 26; height: 26 }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            // ----- Wi-Fi 列表 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "无线网络"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                Text {
                    visible: win.wifiMsg !== ""
                    text: win.wifiMsg
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Item { Layout.fillWidth: true; visible: win.wifiMsg === "" }
                Rectangle {
                    visible: win.wifiDevice !== null
                    width: 22
                    height: 22
                    radius: 7
                    color: refreshMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                    MouseArea {
                        id: refreshMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.refreshWifi()
                    }
                }
                Text {
                    visible: win.wifiDevice !== null
                    text: win.wifiEnabled ? "点击连接" : "Wi-Fi 已关闭"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }

            // 密码输入
            RowLayout {
                visible: win.wifiPrompt !== null
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    radius: 9
                    color: Theme.alpha(Theme.bgDeep, 0.55)
                    border.width: 1
                    border.color: pwInput.activeFocus ? Theme.borderStrong : Theme.borderSoft
                    TextInput {
                        id: pwInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        echoMode: TextInput.Password
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.ink
                        clip: true
                        onTextChanged: win.wifiPassword = text
                        onAccepted: win.submitWifi()
                        Keys.onEscapePressed: win.cancelWifiPrompt()
                        Text {
                            visible: pwInput.text === ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: "输入 “" + (win.wifiPrompt ? win.wifiPrompt.name : "") + "” 的密码…"
                            color: Theme.muted
                            font: pwInput.font
                        }
                    }
                }
                Rectangle {
                    width: 54
                    height: 34
                    radius: 9
                    color: connectMa.containsMouse ? Theme.alpha(Theme.accent, 0.30) : Theme.alpha(Theme.accent, 0.18)
                    border.width: 1
                    border.color: Theme.alpha(Theme.accent, 0.5)
                    Text {
                        anchors.centerIn: parent
                        text: "连接"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                    MouseArea {
                        id: connectMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.submitWifi()
                    }
                }
                Rectangle {
                    width: 34
                    height: 34
                    radius: 9
                    color: cancelWiMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : Theme.alpha(Theme.text, 0.05)
                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                    MouseArea {
                        id: cancelWiMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.cancelWifiPrompt()
                    }
                }
            }

            // Wi-Fi 网络
            Column {
                visible: win.wifiEnabled && win.wifiNets.length > 0
                Layout.fillWidth: true
                spacing: 2
                Repeater {
                    model: win.wifiNets
                    delegate: Rectangle {
                        id: netRow
                        required property var modelData

                        width: parent.width
                        height: 30
                        radius: 8
                        color: netMa.containsMouse ? Theme.alpha(Theme.text, 0.07) : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8
                            Text {
                                text: win.signalGlyph(netRow.modelData.signalStrength)
                                color: netRow.modelData.connected ? Theme.accent : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                            }
                            Text {
                                text: netRow.modelData.name
                                color: netRow.modelData.connected ? Theme.accent : Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                font.weight: netRow.modelData.connected ? Font.DemiBold : Font.Normal
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                visible: netRow.modelData.connected
                                text: "已连接"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                            Text {
                                visible: netRow.modelData.security !== WifiSecurityType.Open
                                text: ""
                                color: Theme.muted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                            Text {
                                text: win.signalPct(netRow.modelData.signalStrength) + "%"
                                color: Theme.muted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                        MouseArea {
                            id: netMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (netRow.modelData.connected) netRow.modelData.disconnect()
                                else win.connectWifi(netRow.modelData)
                            }
                        }
                    }
                }
            }
            Text {
                visible: win.wifiEnabled && win.wifiNets.length === 0
                text: "正在搜索附近的网络…"
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 11
            }

            // ----- 蓝牙列表 -----
            RowLayout {
                visible: win.btAvailable
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "蓝牙设备"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                Item { Layout.fillWidth: true }
                Text {
                    visible: win.btEnabled && win.btDevices.length === 0
                    text: "暂无已配对设备"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }

            Column {
                visible: win.btAvailable && win.btEnabled && win.btDevices.length > 0
                Layout.fillWidth: true
                spacing: 2
                Repeater {
                    model: win.btDevices
                    delegate: Rectangle {
                        id: btRow
                        required property var modelData

                        width: parent.width
                        height: 30
                        radius: 8
                        color: btMa.containsMouse ? Theme.alpha(Theme.text, 0.07) : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8
                            Text {
                                text: btRow.modelData.icon ? "" : ""
                                color: btRow.modelData.connected ? Theme.blue : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                            }
                            Text {
                                text: btRow.modelData.name
                                color: btRow.modelData.connected ? Theme.text : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                visible: btRow.modelData.batteryAvailable
                                text: Math.round(btRow.modelData.battery * 100) + "%"
                                color: Theme.muted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                            Text {
                                text: btRow.modelData.connected ? "断开" : "连接"
                                color: btRow.modelData.connected ? Theme.orange : Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                        MouseArea {
                            id: btMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.toggleBtDevice(btRow.modelData)
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            // ----- 电源操作 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                PowerButton {
                    Layout.fillWidth: true
                    glyph: ""
                    label: "锁屏"
                    tint: Theme.accent
                    onClicked: win.requestPower("lock")
                }
                PowerButton {
                    Layout.fillWidth: true
                    glyph: ""
                    label: "挂起"
                    tint: Theme.blue
                    onClicked: win.requestPower("suspend")
                }
                PowerButton {
                    Layout.fillWidth: true
                    glyph: ""
                    label: "注销"
                    tint: Theme.yellow
                    armed: win.pendingAction === "logout"
                    onClicked: win.requestPower("logout")
                }
                PowerButton {
                    Layout.fillWidth: true
                    glyph: ""
                    label: "重启"
                    tint: Theme.orange
                    armed: win.pendingAction === "reboot"
                    onClicked: win.requestPower("reboot")
                }
                PowerButton {
                    Layout.fillWidth: true
                    glyph: ""
                    label: "关机"
                    tint: Theme.red
                    armed: win.pendingAction === "poweroff"
                    onClicked: win.requestPower("poweroff")
                }
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
