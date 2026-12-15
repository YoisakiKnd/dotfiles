import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Flickable {
    id: page
    clip: true
    contentWidth: width
    contentHeight: col.implicitHeight + 6
    boundsBehavior: Flickable.StopAtBounds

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
        return arr.slice(0, 8)
    }
    readonly property string activeIp: {
        var ds = Networking.devices.values
        for (var i = 0; i < ds.length; i++) {
            if (ds[i].connected && ds[i].address && ds[i].address !== "" && ds[i].name !== "lo") return ds[i].address
        }
        return ""
    }
    property var wifiPrompt: null
    property string wifiPassword: ""
    property string feedback: ""
    property string ipAddr: "--"

    function refreshIp() {
        ipProc.exec(["sh", "-c", "hostname -I 2>/dev/null | awk '{print $1}'"])
    }
    property Process ipProc: Process {
        id: ipProc
        command: ["sh", "-c", "true"]
        stdout: StdioCollector {
            onStreamFinished: page.ipAddr = this.text.trim() !== "" ? this.text.trim() : "--"
        }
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
    function refreshWifi() {
        if (!page.wifiDevice) return
        page.wifiDevice.scannerEnabled = false
        page.wifiDevice.scannerEnabled = true
    }
    function connectWifi(n) {
        if (!n) return
        if (n.known) {
            n.connect()
            page.feedback = "正在连接 " + n.name + "…"
            return
        }
        if (n.security === WifiSecurityType.Open) {
            n.connect()
            page.feedback = "正在连接 " + n.name + "…"
            return
        }
        page.wifiPrompt = n
        page.wifiPassword = ""
        pwTimer.restart()
    }
    function submitWifi() {
        if (!page.wifiPrompt) return
        var ssid = page.wifiPrompt.name
        var pw = page.wifiPassword
        page.wifiPrompt = null
        page.wifiPassword = ""
        Quickshell.execDetached(["nmcli", "device", "wifi", "connect", ssid, "password", pw])
        page.feedback = "正在连接 " + ssid + "…"
    }
    function cancelWifiPrompt() {
        page.wifiPrompt = null
        page.wifiPassword = ""
        if (pwInput) pwInput.text = ""
    }

    function stopScan() {
        scanTimer.stop()
        if (page.wifiDevice) page.wifiDevice.scannerEnabled = false
    }
    function startScan() {
        page.feedback = ""
        page.refreshIp()
        if (page.wifiDevice && page.wifiEnabled) {
            page.wifiDevice.scannerEnabled = true
            scanTimer.restart()
        }
    }

    onVisibleChanged: {
        if (visible) startScan()
        else stopScan()
    }
    Component.onCompleted: {
        if (visible) startScan()
    }
    Component.onDestruction: stopScan()

    Timer {
        id: scanTimer
        interval: 6000
        repeat: true
        onTriggered: if (page.visible && page.wifiDevice && page.wifiEnabled) page.wifiDevice.scannerEnabled = true
    }
    Timer {
        id: pwTimer
        interval: 80
        onTriggered: if (pwInput) pwInput.forceActiveFocus()
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 当前连接 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "当前连接"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 18
                rowSpacing: 6
                Text { text: "接口"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: Metrics.netIface !== "" ? Metrics.netIface : "未连接"; color: Theme.text; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: "类型"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text {
                    text: Metrics.netIface === "" ? "--" : (Metrics.netIface.indexOf("wl") === 0 ? "Wi-Fi" : "有线")
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                }
                Text { text: "网络名称"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: Metrics.netSsid !== "" ? Metrics.netSsid : "--"; color: Theme.text; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: "IP 地址"; color: Theme.muted; font.family: Theme.fontMono; font.pixelSize: 11 }
                Text { text: page.ipAddr; color: Theme.text; font.family: Theme.fontMono; font.pixelSize: 11 }
            }
        }

        // ---------- 无线网络 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    text: "无线网络（Wi-Fi）"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                Switch {
                    checked: page.wifiEnabled
                    onToggled: (v) => {
                        Networking.wifiEnabled = v
                        page.feedback = v ? "Wi-Fi 已开启" : "Wi-Fi 已关闭"
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    text: page.feedback !== "" ? page.feedback : (page.wifiEnabled ? "点击网络连接 / 断开（企业认证与隐藏网络请用 nmcli）" : "Wi-Fi 已关闭")
                    color: page.feedback !== "" ? Theme.accent : Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Rectangle {
                    width: 26
                    height: 26
                    radius: 8
                    color: refreshMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : Theme.alpha(Theme.text, 0.04)
                    border.width: 1
                    border.color: Theme.borderSoft
                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                    MouseArea {
                        id: refreshMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.refreshWifi()
                    }
                }
            }

            // 密码输入
            RowLayout {
                visible: page.wifiPrompt !== null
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
                        onTextChanged: page.wifiPassword = text
                        onAccepted: page.submitWifi()
                        Keys.onEscapePressed: page.cancelWifiPrompt()
                        Text {
                            visible: pwInput.text === ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: "输入 “" + (page.wifiPrompt ? page.wifiPrompt.name : "") + "” 的密码…"
                            color: Theme.muted
                            font: pwInput.font
                        }
                    }
                }
                ActionPill {
                    width: 58
                    height: 34
                    text: "连接"
                    onClicked: page.submitWifi()
                }
                ActionPill {
                    width: 48
                    height: 34
                    text: "取消"
                    onClicked: page.cancelWifiPrompt()
                }
            }

            Column {
                visible: page.wifiEnabled && page.wifiNets.length > 0
                Layout.fillWidth: true
                spacing: 2
                Repeater {
                    model: page.wifiNets
                    delegate: Rectangle {
                        id: netRow
                        required property var modelData
                        width: parent.width
                        height: 36
                        radius: 9
                        color: page.wifiPrompt === netRow.modelData
                            ? Theme.alpha(Theme.accent, 0.14)
                            : (netMa.containsMouse ? Theme.alpha(Theme.text, 0.07) : "transparent")

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8
                            Text {
                                text: page.signalGlyph(netRow.modelData.signalStrength)
                                color: netRow.modelData.connected ? Theme.accent : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                            }
                            Text {
                                Layout.fillWidth: true
                                text: netRow.modelData.name
                                color: netRow.modelData.connected ? Theme.accent : Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                font.weight: netRow.modelData.connected ? Font.DemiBold : Font.Normal
                                elide: Text.ElideRight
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
                                text: page.signalPct(netRow.modelData.signalStrength) + "%"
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
                                if (netRow.modelData.connected) {
                                    netRow.modelData.disconnect()
                                    page.feedback = "正在断开 " + netRow.modelData.name + "…"
                                } else {
                                    page.connectWifi(netRow.modelData)
                                }
                            }
                        }
                    }
                }
            }
            Text {
                visible: page.wifiEnabled && page.wifiNets.length === 0
                text: "正在搜索附近的网络…"
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 11
            }
        }
    }
}
