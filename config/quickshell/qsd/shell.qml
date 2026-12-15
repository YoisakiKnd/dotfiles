//@ pragma IconTheme Adwaita
// qsd — Quickshell 桌面外壳（niri 版）
// 主色 #a6d189 · 暗夜磨砂绿 · 字体 Maple Mono NF CN
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.Notifications
import Quickshell.Services.SystemTray
import Quickshell.Services.Mpris
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.components

ShellRoot {
    id: root

    property bool osdReady: false
    property var mainScreen: {
        var s = Quickshell.screens
        for (var i = 0; i < s.length; i++) {
            if (s[i].name === "eDP-2") return s[i]
        }
        return s.length > 0 ? s[0] : null
    }

    // 绑定默认音频设备的属性（使 volume/muted 可读写）
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    // 每个屏幕一条顶栏
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    // 点击面板外部关闭（处于 Top 层，面板在 Overlay 层之上）
    Variants {
        model: Quickshell.screens
        Backdrop {}
    }

    // 常驻轻量浮层（需要瞬时触发）
    Osd { screenInfo: root.mainScreen }
    NotificationPopups { screenInfo: root.mainScreen }

    // 按需加载的面板（LazyLoader 显著降低常驻内存，关闭即释放）
    LazyLoader {
        active: UiState.controlOpen
        ControlCenter { screenInfo: root.mainScreen }
    }
    LazyLoader {
        active: UiState.dashboardOpen
        Dashboard { screenInfo: root.mainScreen }
    }
    LazyLoader {
        active: UiState.launcherOpen
        Launcher { screenInfo: root.mainScreen }
    }
    LazyLoader {
        active: UiState.notifOpen
        NotificationCenter { screenInfo: root.mainScreen }
    }
    LazyLoader {
        active: UiState.clipboardOpen
        ClipboardPanel { screenInfo: root.mainScreen }
    }
    LazyLoader {
        active: UiState.settingsOpen
        SettingsPanel { screenInfo: root.mainScreen }
    }

    // Quickshell 原生锁屏（常驻实例，未锁定时不映射 surface，可安全软重载）
    LockScreen {
        id: lockScreen
    }

    // ---------------- IPC ----------------
    IpcHandler {
        target: "launcher"
        function toggle(): void { UiState.toggle("launcher") }
        function close(): void { if (UiState.launcherOpen) UiState.closeAll() }
    }
    IpcHandler {
        target: "control"
        function toggle(): void { UiState.toggle("control") }
    }
    IpcHandler {
        target: "dashboard"
        function toggle(): void { UiState.toggle("dashboard") }
    }
    IpcHandler {
        target: "notifs"
        function toggle(): void { UiState.toggle("notifs") }
    }
    IpcHandler {
        target: "osd"
        function show(kind: string, value: real): void { UiState.showOsd(kind, value, false) }
    }
    IpcHandler {
        target: "clipboard"
        function toggle(): void { UiState.toggle("clipboard") }
    }
    IpcHandler {
        target: "settings"
        function toggle(): void { UiState.toggle("settings") }
        function open(tab: string): void { UiState.openSettings(tab) }
    }
    IpcHandler {
        target: "lock"
        function lock(): string {
            if (!Config.enableQuickshellLock) return "disabled"
            lockScreen.locked = true
            return "ok"
        }
        function forceUnlock(): string {
            lockScreen.locked = false
            return "ok"
        }
        function status(): string {
            return "locked=" + lockScreen.locked + " secure=" + lockScreen.secure
        }
    }
    IpcHandler {
        target: "shell"
        function close(): void { UiState.closeAll() }
        function reload(): void { Quickshell.reload(false) }
    }

    // ---------------- OSD 触发 ----------------
    Connections {
        id: sinkConn
        target: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
        function onVolumeChanged() {
            if (!root.osdReady || !sinkConn.target) return
            UiState.showOsd("volume", sinkConn.target.volume, sinkConn.target.muted)
        }
        function onMutedChanged() {
            if (!root.osdReady || !sinkConn.target) return
            UiState.showOsd("volume", sinkConn.target.volume, sinkConn.target.muted)
        }
    }
    Connections {
        id: sourceConn
        target: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.audio : null
        function onVolumeChanged() {
            if (!root.osdReady || !sourceConn.target) return
            UiState.showOsd("mic", sourceConn.target.volume, sourceConn.target.muted)
        }
        function onMutedChanged() {
            if (!root.osdReady || !sourceConn.target) return
            UiState.showOsd("mic", sourceConn.target.volume, sourceConn.target.muted)
        }
    }
    Connections {
        target: UiState
        function onLockRequested() {
            if (Config.enableQuickshellLock) lockScreen.locked = true
        }
    }
    Connections {
        target: Metrics
        function onBrightnessChanged() {
            if (!root.osdReady) return
            if (Metrics.brightness >= 0) UiState.showOsd("brightness", Metrics.brightness, false)
        }
    }

    Timer {
        interval: 2200
        running: true
        onTriggered: root.osdReady = true
    }

    Component.onCompleted: {
        console.warn("qsd ready — screens=" + Quickshell.screens.length + " main=" + (root.mainScreen ? root.mainScreen.name : "none"))
    }
}
