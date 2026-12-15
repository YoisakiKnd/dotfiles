pragma Singleton
import QtQuick

QtObject {
    id: theme

    // ---- 字体 ----
    readonly property string fontMono: "Maple Mono NF CN"
    readonly property string fontSans: "Adwaita Sans"
    readonly property string fontEmoji: "Noto Color Emoji"

    // ---- 动态主色（默认 Sage Obsidian #a6d189，可在设置中实时切换）----
    readonly property color accent: Settings.accentColor
    readonly property color accentHi: Settings.accentHi
    readonly property color accentDim: Qt.darker(accent, 1.25)
    readonly property color accentDeep: Qt.darker(accent, 1.85)
    readonly property color teal: "#81c8be"
    readonly property color blue: "#85c1dc"
    readonly property color purple: "#ca9ee6"
    readonly property color pink: "#f4b8e4"
    readonly property color red: "#e78284"
    readonly property color orange: "#ef9f76"
    readonly property color yellow: "#e5c890"

    readonly property color bgDeep: "#0f1310"
    readonly property color bgBase: "#141916"
    readonly property color surface: "#1f2722"
    readonly property color surfaceHi: "#26322b"
    readonly property color text: "#eef5ee"
    readonly property color textDim: "#bfd0c3"
    readonly property color muted: "#7c8e80"
    readonly property color ink: "#0d120e"

    // ---- 半透明表面（随毛玻璃通透度档位实时联动）----
    readonly property real _barAlpha: Settings.glassPreset === "clear" ? 0.56 : (Settings.glassPreset === "deep" ? 0.86 : 0.72)
    readonly property real _panelAlpha: Settings.glassPreset === "clear" ? 0.74 : (Settings.glassPreset === "deep" ? 0.93 : 0.86)
    readonly property real _cardAlpha: Settings.glassPreset === "clear" ? 0.48 : (Settings.glassPreset === "deep" ? 0.76 : 0.62)

    readonly property color glass: Qt.rgba(18 / 255, 23 / 255, 20 / 255, _barAlpha)
    readonly property color glassStrong: Qt.rgba(17 / 255, 22 / 255, 19 / 255, _panelAlpha)
    readonly property color glassCard: Qt.rgba(31 / 255, 39 / 255, 34 / 255, _cardAlpha)
    readonly property color glassHi: Qt.rgba(38 / 255, 50 / 255, 43 / 255, 0.84)
    readonly property color glassSheen: Qt.rgba(accentHi.r, accentHi.g, accentHi.b, 0.30)
    readonly property color border: Qt.rgba(accent.r, accent.g, accent.b, 0.42)
    readonly property color borderSoft: Qt.rgba(accent.r, accent.g, accent.b, 0.20)
    readonly property color borderStrong: Qt.rgba(accent.r, accent.g, accent.b, 0.72)
    readonly property color divider: Qt.rgba(accent.r, accent.g, accent.b, 0.14)

    // ---- 尺寸 ----
    readonly property int radius: 14
    readonly property int radiusSm: 10
    readonly property int radiusXs: 8
    readonly property int barHeight: Settings.barHeight
    readonly property int barMargin: 8
    readonly property int panelWidth: 440

    // ---- 动效时长（适配 165Hz 高刷屏）----
    readonly property int animFast: 140
    readonly property int animNormal: 200
    readonly property int animSlow: 280

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a)
    }
}
