pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    // 当前打开的模态面板："", "launcher", "control", "dashboard", "notifs", "clipboard", "settings"
    property string activePanel: ""
    property string settingsTab: "appearance"
    readonly property bool launcherOpen: activePanel === "launcher"
    readonly property bool controlOpen: activePanel === "control"
    readonly property bool dashboardOpen: activePanel === "dashboard"
    readonly property bool notifOpen: activePanel === "notifs"
    readonly property bool clipboardOpen: activePanel === "clipboard"
    readonly property bool settingsOpen: activePanel === "settings"

    signal lockRequested()

    // ---- OSD ----
    property bool osdVisible: false
    property string osdKind: "volume"
    property real osdValue: 0
    property bool osdMuted: false

    function toggle(name) {
        root.activePanel = (root.activePanel === name) ? "" : name
    }
    function open(name) {
        root.activePanel = name
    }
    function openSettings(tab) {
        if (tab && tab !== "") root.settingsTab = tab
        root.activePanel = "settings"
    }
    function closeAll() {
        root.activePanel = ""
    }
    function showOsd(kind, value, muted) {
        root.osdKind = kind
        root.osdValue = Math.max(0, Math.min(1, value))
        root.osdMuted = muted === true
        root.osdVisible = true
        osdTimer.restart()
    }

    // 仪表盘打开时通知 monitor.sh 切为高频 GPU 采样，关闭后降频省电
    onDashboardOpenChanged: {
        if (dashboardOpen) {
            dashFlagProc.exec(["sh", "-c", "touch \"${XDG_RUNTIME_DIR:-/tmp}/qsd-dashboard-open\""])
        } else {
            dashFlagProc.exec(["sh", "-c", "rm -f \"${XDG_RUNTIME_DIR:-/tmp}/qsd-dashboard-open\""])
        }
    }

    Component.onCompleted: {
        dashFlagProc.exec(["sh", "-c", "rm -f \"${XDG_RUNTIME_DIR:-/tmp}/qsd-dashboard-open\""])
    }

    property Process dashFlagProc: Process {
        id: dashFlagProc
        command: ["sh", "-c", "true"]
    }

    property Timer osdTimer: Timer {
        id: osdTimer
        interval: 1600
        onTriggered: root.osdVisible = false
    }
}
