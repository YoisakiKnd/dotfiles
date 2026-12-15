pragma Singleton
import QtQuick
import Quickshell

QtObject {
    // ---- 天气 ----
    // 开关与城市已移到「设置」界面（Settings.qml / settings.json）
    property int weatherIntervalMin: 30

    // ---- 行为 ----
    // Quickshell 锁屏（WlSessionLock + PAM），已启用并验证。
    // 触发：qs -c qsd ipc call lock lock（niri 快捷键 / swayidle / 控制中心均走此通道）
    property bool enableQuickshellLock: true

    readonly property string scriptDir: Quickshell.shellDir + "/scripts"
}
