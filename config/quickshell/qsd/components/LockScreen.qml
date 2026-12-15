// Quickshell 锁屏（WlSessionLock + PAM）
// 注意：WlSessionLock 的默认属性就是 surface(Component)，除 WlSessionLockSurface 外
// 不要再直接声明其它子对象，否则会替换掉 surface 组件导致锁屏中止。
// 触发：qs -c qsd ipc call lock lock
// 应急解锁：qs -c qsd ipc call lock forceUnlock
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Services.UPower

WlSessionLock {
    id: lock
    locked: false

    property string wallpaper: Settings.wallpaper

    surface: Component {
        WlSessionLockSurface {
            id: surface
            color: Theme.bgDeep

            // 认证状态放在 surface 内部（多屏时各自独立，单屏体验一致）
            property string password: ""
            property string errorText: ""
            property bool authInProgress: false
            property bool entered: false

            readonly property var bat: UPower.displayDevice
            readonly property bool batPresent: (bat && bat.isPresent) || Metrics.batPct >= 0
            readonly property int batPct: (bat && bat.isPresent) ? Math.round(bat.percentage * 100) : Math.round(Metrics.batPct)
            readonly property bool batCharging: bat && bat.isPresent ? (bat.state === 1 || bat.state === 5) : false
            readonly property bool netConnected: Metrics.netIface !== ""
            readonly property string netLabel: netConnected
                ? (Metrics.netIface.indexOf("wl") === 0 ? (Metrics.netSsid !== "" ? Metrics.netSsid : "Wi-Fi") : "有线")
                : "离线"

            function tryUnlock() {
                if (surface.authInProgress) return
                if (surface.password === "") return
                surface.errorText = ""
                surface.authInProgress = true
                if (!pam.start()) {
                    surface.authInProgress = false
                    surface.errorText = "无法启动 PAM 认证"
                    shakeAnim.restart()
                }
            }

            Image {
                anchors.fill: parent
                source: lock.wallpaper
                fillMode: Image.PreserveAspectCrop
            }

            // 暗角渐变遮罩，让前景玻璃卡片与时钟更通透锐利
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(10 / 255, 14 / 255, 11 / 255, 0.56) }
                    GradientStop { position: 0.5; color: Qt.rgba(12 / 255, 16 / 255, 13 / 255, 0.46) }
                    GradientStop { position: 1.0; color: Qt.rgba(8 / 255, 11 / 255, 9 / 255, 0.72) }
                }
            }

            // 顶部微状态胶囊栏
            Rectangle {
                anchors.top: parent.top
                anchors.topMargin: 28
                anchors.horizontalCenter: parent.horizontalCenter
                width: statusRow.implicitWidth + 28
                height: 32
                radius: 16
                color: Qt.rgba(17 / 255, 22 / 255, 19 / 255, 0.76)
                border.color: Theme.borderSoft
                border.width: 1
                opacity: surface.entered ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic } }

                Row {
                    id: statusRow
                    anchors.centerIn: parent
                    spacing: 14

                    Row {
                        spacing: 5
                        Text {
                            text: ""
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: Quickshell.env("USER") || "<user>"
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        spacing: 5
                        Text {
                            text: surface.netConnected ? (Metrics.netIface.indexOf("wl") === 0 ? "" : "") : "󰖪"
                            color: surface.netConnected ? Theme.teal : Theme.red
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: surface.netLabel
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        visible: surface.batPresent
                        spacing: 5
                        Text {
                            text: surface.batCharging ? "" : ""
                            color: surface.batPct <= 15 && !surface.batCharging ? Theme.red : Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: surface.batPct + "%"
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            // 中央暗夜磨砂卡片
            Rectangle {
                id: lockCard
                anchors.centerIn: parent
                width: 420
                height: mainCol.implicitHeight + 52
                radius: 22
                color: Qt.rgba(16 / 255, 21 / 255, 18 / 255, 0.78)
                border.color: surface.errorText !== ""
                    ? Theme.alpha(Theme.red, 0.72)
                    : (surface.authInProgress ? Theme.teal : Theme.border)
                border.width: 1
                opacity: surface.entered ? 1 : 0
                scale: surface.entered ? 1 : 0.96
                Behavior on opacity { NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic } }
                Behavior on scale { NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic } }
                Behavior on border.color { ColorAnimation { duration: 180 } }

                // 顶部玻璃高光条
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 36
                    anchors.rightMargin: 36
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
                    anchors.centerIn: parent
                    width: parent.width - 56
                    spacing: 14

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: Theme.text
                        font.family: Theme.fontMono
                        font.pixelSize: 78
                        font.weight: Font.Bold
                        font.letterSpacing: 2
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: {
                            var d = clock.date
                            var wd = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][d.getDay()]
                            return d.getFullYear() + "年" + (d.getMonth() + 1) + "月" + d.getDate() + "日 · " + wd
                        }
                        color: Theme.textDim
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                    }

                    // 鼠尾草绿 → 青碧微分隔装饰条
                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 72
                        height: 2
                        radius: 1
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: Theme.accent }
                            GradientStop { position: 1.0; color: Theme.teal }
                        }
                    }

                    Item { height: 4; width: 1 }

                    // 密码输入框容器（支持密码错误左右抖动反馈）
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 48

                        Rectangle {
                            id: pwBox
                            width: parent.width
                            height: parent.height
                            x: 0
                            radius: 14
                            color: Qt.rgba(12 / 255, 16 / 255, 13 / 255, 0.85)
                            border.color: surface.errorText !== ""
                                ? Theme.red
                                : (surface.authInProgress
                                    ? Theme.teal
                                    : (pw.activeFocus ? Theme.borderStrong : Theme.borderSoft))
                            border.width: pw.activeFocus || surface.errorText !== "" ? 1.5 : 1
                            Behavior on border.color { ColorAnimation { duration: 150 } }

                            SequentialAnimation {
                                id: shakeAnim
                                NumberAnimation { target: pwBox; property: "x"; to: -10; duration: 45 }
                                NumberAnimation { target: pwBox; property: "x"; to: 10; duration: 55 }
                                NumberAnimation { target: pwBox; property: "x"; to: -6; duration: 50 }
                                NumberAnimation { target: pwBox; property: "x"; to: 6; duration: 45 }
                                NumberAnimation { target: pwBox; property: "x"; to: 0; duration: 40 }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 10

                                Text {
                                    text: surface.authInProgress ? "" : ""
                                    color: surface.errorText !== ""
                                        ? Theme.red
                                        : (surface.authInProgress ? Theme.teal : Theme.accent)
                                    font.family: Theme.fontMono
                                    font.pixelSize: 15
                                }

                                TextInput {
                                    id: pw
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    verticalAlignment: TextInput.AlignVCenter
                                    echoMode: TextInput.Password
                                    passwordCharacter: "●"
                                    color: Theme.text
                                    font.family: Theme.fontMono
                                    font.pixelSize: 15
                                    selectionColor: Theme.accent
                                    selectedTextColor: Theme.ink
                                    focus: true
                                    inputMethodHints: Qt.ImhSensitiveData
                                    onTextChanged: {
                                        surface.password = text
                                        if (text !== "" && surface.errorText !== "") surface.errorText = ""
                                    }
                                    onAccepted: surface.tryUnlock()
                                    Text {
                                        visible: pw.text === ""
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: surface.authInProgress ? "正在验证…" : "输入密码解锁"
                                        color: Theme.muted
                                        font: pw.font
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        visible: surface.errorText !== ""
                        text: surface.errorText
                        color: Theme.red
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        visible: surface.errorText === ""
                        text: surface.authInProgress ? "正在校验身份…" : "Enter 解锁 · Sage Obsidian"
                        color: surface.authInProgress ? Theme.teal : Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                }
            }

            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }

            Timer {
                id: pwTimer
                interval: 120
                running: true
                onTriggered: {
                    surface.entered = true
                    pw.forceActiveFocus()
                }
            }

            Component.onCompleted: pwTimer.restart()

            PamContext {
                id: pam
                configDirectory: Quickshell.shellDir + "/pam"
                config: "qsd-lock"
                user: Quickshell.env("USER") || "<user>"

                onPamMessage: {
                    if (this.responseRequired) this.respond(surface.password)
                }
                onCompleted: (result) => {
                    surface.authInProgress = false
                    if (result === PamResult.Success) {
                        surface.errorText = ""
                        surface.password = ""
                        lock.locked = false
                    } else {
                        surface.errorText = "密码错误，请重试"
                        surface.password = ""
                        pw.text = ""
                        shakeAnim.restart()
                        pwTimer.restart()
                    }
                }
                onError: (err) => {
                    surface.authInProgress = false
                    surface.errorText = "认证出错: " + err
                    surface.password = ""
                    pw.text = ""
                    shakeAnim.restart()
                    pwTimer.restart()
                }
            }
        }
    }
}
