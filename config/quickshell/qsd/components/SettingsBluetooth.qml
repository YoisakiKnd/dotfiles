import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

Flickable {
    id: page
    clip: true
    contentWidth: width
    contentHeight: col.implicitHeight + 10
    boundsBehavior: Flickable.StopAtBounds

    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btAvailable: btAdapter !== null && btAdapter !== undefined
    readonly property bool btEnabled: btAvailable ? btAdapter.enabled : false
    readonly property bool btDiscovering: btAvailable ? btAdapter.discovering : false

    readonly property var pairedDevices: {
        if (!btAdapter || !btAdapter.devices) return []
        var arr = btAdapter.devices.values.slice(0)
        arr = arr.filter(function(d) { return d && (d.paired || d.bonded || d.connected) })
        arr.sort(function(a, b) { return (b.connected ? 1 : 0) - (a.connected ? 1 : 0) })
        return arr
    }
    readonly property var nearbyDevices: {
        if (!btAdapter || !btAdapter.devices) return []
        var arr = btAdapter.devices.values.slice(0)
        arr = arr.filter(function(d) {
            if (!d || d.paired || d.bonded || d.connected) return false
            var nm = (d.name || d.deviceName || "").trim()
            return nm !== "" && nm !== d.address
        })
        return arr.slice(0, 10)
    }
    property string feedback: ""

    function devName(d) {
        if (!d) return ""
        return (d.name && d.name !== "") ? d.name : ((d.deviceName && d.deviceName !== "") ? d.deviceName : d.address)
    }
    function toggleDevice(d) {
        if (!d) return
        if (d.connected) {
            d.disconnect()
            page.feedback = "正在断开 " + devName(d) + "…"
        } else {
            d.connect()
            page.feedback = "正在连接 " + devName(d) + "…"
        }
    }
    function pairDevice(d) {
        if (!d) return
        d.trusted = true
        d.pair()
        page.feedback = "正在配对 " + devName(d) + "…"
    }
    function forgetDevice(d) {
        if (!d) return
        var nm = devName(d)
        d.forget()
        page.feedback = "已移除设备 " + nm
    }
    function stopDiscovery() {
        if (page.btAdapter && page.btAdapter.discovering) page.btAdapter.discovering = false
    }

    onVisibleChanged: if (!visible) stopDiscovery()
    Component.onDestruction: stopDiscovery()

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 适配器控制 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    text: "蓝牙适配器" + (page.btAdapter && page.btAdapter.name ? " · " + page.btAdapter.name : "")
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                Switch {
                    visible: page.btAvailable
                    checked: page.btEnabled
                    onToggled: (v) => {
                        if (page.btAdapter) {
                            if (!v) page.btAdapter.discovering = false
                            page.btAdapter.enabled = v
                        }
                        page.feedback = v ? "蓝牙已开启" : "蓝牙已关闭"
                    }
                }
            }

            RowLayout {
                visible: page.btAvailable && page.btEnabled
                Layout.fillWidth: true
                spacing: 8
                ActionPill {
                    Layout.fillWidth: true
                    text: page.btDiscovering ? "停止扫描附近设备" : "扫描附近新设备"
                    active: page.btDiscovering
                    onClicked: {
                        if (!page.btAdapter) return
                        page.btAdapter.discovering = !page.btAdapter.discovering
                        page.feedback = page.btAdapter.discovering ? "正在扫描附近蓝牙设备…" : "已停止扫描"
                    }
                }
                ActionPill {
                    width: 110
                    text: page.btAdapter && page.btAdapter.discoverable ? "可被发现: 开" : "可被发现: 关"
                    active: page.btAdapter && page.btAdapter.discoverable
                    onClicked: {
                        if (!page.btAdapter) return
                        page.btAdapter.discoverable = !page.btAdapter.discoverable
                    }
                }
            }

            Text {
                visible: !page.btAvailable
                text: "未检测到蓝牙适配器"
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 11
            }
        }

        // ---------- 已配对设备 ----------
        Card {
            visible: page.btAvailable && page.btEnabled
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "已配对设备（" + page.pairedDevices.length + "）"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Column {
                visible: page.pairedDevices.length > 0
                Layout.fillWidth: true
                spacing: 5
                Repeater {
                    model: page.pairedDevices
                    delegate: Rectangle {
                        id: btRow
                        required property var modelData
                        width: parent.width
                        height: 44
                        radius: 10
                        color: btRow.modelData.connected ? Theme.alpha(Theme.blue, 0.14) : Theme.alpha(Theme.text, 0.03)
                        border.width: 1
                        border.color: btRow.modelData.connected ? Theme.alpha(Theme.blue, 0.45) : Theme.borderSoft

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 8
                            spacing: 8
                            Text {
                                text: ""
                                color: btRow.modelData.connected ? Theme.blue : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    Layout.fillWidth: true
                                    text: page.devName(btRow.modelData)
                                    color: Theme.text
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: (btRow.modelData.connected ? "已连接" : "未连接")
                                        + (btRow.modelData.batteryAvailable ? (" · 电量 " + Math.round(btRow.modelData.battery * 100) + "%") : "")
                                    color: btRow.modelData.connected ? Theme.blue : Theme.muted
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                }
                            }
                            ActionPill {
                                width: 62; height: 28
                                text: btRow.modelData.connected ? "断开" : "连接"
                                active: btRow.modelData.connected
                                onClicked: page.toggleDevice(btRow.modelData)
                            }
                            ActionPill {
                                width: 54; height: 28
                                text: "移除"
                                danger: true
                                onClicked: page.forgetDevice(btRow.modelData)
                            }
                        }
                    }
                }
            }

            Text {
                visible: page.pairedDevices.length === 0
                text: "暂无已配对设备，点击上方「扫描附近新设备」即可配对"
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 11
            }
        }

        // ---------- 附近新设备 ----------
        Card {
            visible: page.btAvailable && page.btEnabled && (page.btDiscovering || page.nearbyDevices.length > 0)
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: page.btDiscovering ? "附近可配对设备（扫描中…）" : "附近已发现设备"
                color: Theme.teal
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Column {
                visible: page.nearbyDevices.length > 0
                Layout.fillWidth: true
                spacing: 5
                Repeater {
                    model: page.nearbyDevices
                    delegate: Rectangle {
                        id: newRow
                        required property var modelData
                        width: parent.width
                        height: 42
                        radius: 10
                        color: Theme.alpha(Theme.text, 0.03)
                        border.width: 1
                        border.color: Theme.borderSoft

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 8
                            spacing: 8
                            Text {
                                text: "󰂯"
                                color: Theme.teal
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    Layout.fillWidth: true
                                    text: page.devName(newRow.modelData)
                                    color: Theme.text
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: newRow.modelData.address || ""
                                    color: Theme.muted
                                    font.family: Theme.fontMono
                                    font.pixelSize: 9
                                }
                            }
                            ActionPill {
                                width: 68; height: 28
                                text: newRow.modelData.pairing ? "配对中" : "配对"
                                onClicked: page.pairDevice(newRow.modelData)
                            }
                        }
                    }
                }
            }

            Text {
                visible: page.nearbyDevices.length === 0
                text: "正在搜索附近开启配对模式的蓝牙设备…"
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 11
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
