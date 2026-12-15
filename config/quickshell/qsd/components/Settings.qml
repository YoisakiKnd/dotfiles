pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    // ---- 持久化设置（~/.config/quickshell/qsd/settings.json）----
    property bool weatherEnabled: true
    property string weatherCity: ""
    property bool showMedia: true
    property bool showStats: true
    property bool showTray: true
    property bool showWindowTitle: true
    property bool showDate: true
    property int cursorSize: 48

    // 个性化：主色、毛玻璃通透度、顶栏高度、壁纸、护眼色温
    property string accentColor: "#a6d189"
    property string accentHi: "#bde6a1"
    property string accentName: "鼠尾草绿"
    property string glassPreset: "balanced"   // "clear" | "balanced" | "deep"
    property int barHeight: 38                // 34 | 38 | 42
    property string wallpaper: (Quickshell.env("HOME") || "/home/<user>") + "/Pictures/Wallpapers/wallpaper.jpg"
    property int nightLightTemp: 4000         // 4500 | 4000 | 3500

    property bool _loaded: false

    readonly property string filePath: Quickshell.shellDir + "/settings.json"

    signal loaded()

    function applyAccent(hex, hiHex, label) {
        root.accentColor = hex
        root.accentHi = hiHex
        root.accentName = label
    }

    function applyLoaded(text) {
        var d = {}
        try { d = JSON.parse((text || "").trim() || "{}") } catch (e) { d = {} }
        if (typeof d.weatherEnabled === "boolean") root.weatherEnabled = d.weatherEnabled
        if (typeof d.weatherCity === "string") root.weatherCity = d.weatherCity
        if (typeof d.showMedia === "boolean") root.showMedia = d.showMedia
        if (typeof d.showStats === "boolean") root.showStats = d.showStats
        if (typeof d.showTray === "boolean") root.showTray = d.showTray
        if (typeof d.showWindowTitle === "boolean") root.showWindowTitle = d.showWindowTitle
        if (typeof d.showDate === "boolean") root.showDate = d.showDate
        if (typeof d.cursorSize === "number") root.cursorSize = Math.max(24, Math.min(72, Math.round(d.cursorSize)))
        if (typeof d.accentColor === "string" && d.accentColor.charAt(0) === "#") root.accentColor = d.accentColor
        if (typeof d.accentHi === "string" && d.accentHi.charAt(0) === "#") root.accentHi = d.accentHi
        if (typeof d.accentName === "string" && d.accentName !== "") root.accentName = d.accentName
        if (d.glassPreset === "clear" || d.glassPreset === "balanced" || d.glassPreset === "deep") root.glassPreset = d.glassPreset
        if (typeof d.barHeight === "number") root.barHeight = Math.max(32, Math.min(46, Math.round(d.barHeight)))
        if (typeof d.wallpaper === "string" && d.wallpaper !== "") root.wallpaper = d.wallpaper
        if (typeof d.nightLightTemp === "number") root.nightLightTemp = Math.max(2800, Math.min(5500, Math.round(d.nightLightTemp)))
        root._loaded = true
        root.loaded()
    }

    function save() {
        if (!root._loaded) return
        var obj = {
            weatherEnabled: root.weatherEnabled,
            weatherCity: root.weatherCity,
            showMedia: root.showMedia,
            showStats: root.showStats,
            showTray: root.showTray,
            showWindowTitle: root.showWindowTitle,
            showDate: root.showDate,
            cursorSize: root.cursorSize,
            accentColor: root.accentColor,
            accentHi: root.accentHi,
            accentName: root.accentName,
            glassPreset: root.glassPreset,
            barHeight: root.barHeight,
            wallpaper: root.wallpaper,
            nightLightTemp: root.nightLightTemp
        }
        saveProc.exec(["sh", "-c", "printf '%s' \"$1\" > \"$2\"", "sh", JSON.stringify(obj), root.filePath])
    }

    function reset() {
        root.weatherEnabled = true
        root.weatherCity = ""
        root.showMedia = true
        root.showStats = true
        root.showTray = true
        root.showWindowTitle = true
        root.showDate = true
        root.cursorSize = 48
        root.accentColor = "#a6d189"
        root.accentHi = "#bde6a1"
        root.accentName = "鼠尾草绿"
        root.glassPreset = "balanced"
        root.barHeight = 38
        root.wallpaper = (Quickshell.env("HOME") || "/home/<user>") + "/Pictures/Wallpapers/wallpaper.jpg"
        root.nightLightTemp = 4000
        root.save()
    }

    Component.onCompleted: loadProc.running = true

    onWeatherEnabledChanged: save()
    onWeatherCityChanged: save()
    onShowMediaChanged: save()
    onShowStatsChanged: save()
    onShowTrayChanged: save()
    onShowWindowTitleChanged: save()
    onShowDateChanged: save()
    onCursorSizeChanged: save()
    onAccentColorChanged: save()
    onAccentHiChanged: save()
    onAccentNameChanged: save()
    onGlassPresetChanged: save()
    onBarHeightChanged: save()
    onWallpaperChanged: save()
    onNightLightTempChanged: save()

    property Process loadProc: Process {
        id: loadProc
        command: ["sh", "-c", "cat \"$HOME/.config/quickshell/qsd/settings.json\" 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: root.applyLoaded(this.text)
        }
        onExited: (exitCode, exitStatus) => {
            if (!root._loaded) root._loaded = true
        }
    }
    property Process saveProc: Process {
        id: saveProc
        command: ["sh", "-c", "true"]
    }
}
