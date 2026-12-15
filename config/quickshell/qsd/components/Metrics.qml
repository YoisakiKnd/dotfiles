pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    // ---- 系统指标 ----
    property real cpu: 0
    property real cpuTemp: -1
    property real gpuTemp: -1
    property real gpuUtil: -1
    property real gpuMemUsed: -1
    property real gpuMemTotal: -1
    property real memTotal: 0        // kB
    property real memAvail: 0        // kB
    property real swapTotal: 0
    property real swapFree: 0
    property real diskUsed: 0        // kB
    property real diskTotal: 0       // kB
    property real netRxBytes: 0
    property real netTxBytes: 0
    property real netRxRate: 0       // B/s
    property real netTxRate: 0       // B/s
    property string netIface: ""
    property string netSsid: ""
    property real fan1: -1
    property real fan2: -1
    property real batPct: -1
    property string batStatus: ""
    property real batHours: -1
    property bool ppAvailable: false

    property real brightness: -1     // 0..1
    property real brightnessMax: 100
    property bool brightnessInit: false

    property real _lastTick: 0
    property real _prevRx: 0
    property real _prevTx: 0
    property bool _netInit: false

    readonly property real memUsed: Math.max(0, memTotal - memAvail)
    readonly property real memPct: memTotal > 0 ? Math.round(100 * (memTotal - memAvail) / memTotal) : 0
    readonly property real diskPct: diskTotal > 0 ? Math.round(100 * diskUsed / diskTotal) : 0
    readonly property real swapUsed: Math.max(0, swapTotal - swapFree)

    // ---- 天气 ----
    property bool weatherOk: false
    property string weatherCity: ""
    property string weatherIcon: ""
    property string weatherTemp: ""
    property string weatherFeels: ""
    property string weatherHumidity: ""
    property string weatherWind: ""
    property string weatherUpdated: ""
    property string weatherError: ""

    function consumeMetrics(line) {
        var t = line.trim()
        if (!t || t.charAt(0) !== "{") return
        var d
        try { d = JSON.parse(t) } catch (e) { return }
        var now = Date.now()
        root.cpu = d.cpu
        root.cpuTemp = d.cpuTemp
        root.gpuTemp = d.gpuTemp
        root.gpuUtil = d.gpuUtil
        root.gpuMemUsed = d.gpuMemUsed
        root.gpuMemTotal = d.gpuMemTotal
        root.memTotal = d.memTotal
        root.memAvail = d.memAvail
        root.swapTotal = d.swapTotal
        root.swapFree = d.swapFree
        root.diskUsed = d.diskUsed
        root.diskTotal = d.diskTotal
        root.fan1 = d.fan1
        root.fan2 = d.fan2
        root.batPct = d.batPct
        root.batStatus = d.batStatus
        root.batHours = d.batHours
        root.ppAvailable = d.pp === 1
        root.netIface = d.netIface || ""
        root.netSsid = d.netSsid || ""
        if (root._netInit) {
            var dt = (now - root._lastTick) / 1000
            if (dt > 0.2) {
                root.netRxRate = Math.max(0, (d.netRx - root._prevRx) / dt)
                root.netTxRate = Math.max(0, (d.netTx - root._prevTx) / dt)
            }
        }
        root._prevRx = d.netRx
        root._prevTx = d.netTx
        root._lastTick = now
        root._netInit = true
    }

    function setBrightness(v) {
        var pct = Math.max(1, Math.min(100, Math.round(v * 100)))
        setBrightProc.exec(["brightnessctl", "--class=backlight", "set", pct + "%"])
    }

    function refreshWeather() {
        if (!Settings.weatherEnabled) return
        weatherProc.exec(["sh", Config.scriptDir + "/weather.sh", Settings.weatherCity])
    }

    property Connections settingsConn: Connections {
        id: settingsConn
        target: Settings
        function onLoaded() {
            root.refreshWeather()
        }
    }

    function consumeWeather(text) {
        var lines = (text || "").trim().split("\n")
        if (lines.length === 0) return
        var line = lines[lines.length - 1].trim()
        if (!line) { root.weatherOk = false; root.weatherError = "天气暂不可用"; return }
        var f = line.split("|")
        if (f.length < 6) { root.weatherOk = false; root.weatherError = "天气暂不可用"; return }
        root.weatherCity = f[0].trim()
        root.weatherIcon = f[1].trim()
        root.weatherTemp = f[2].trim()
        root.weatherFeels = f[3].trim()
        root.weatherHumidity = f[4].trim()
        root.weatherWind = f[5].trim()
        root.weatherUpdated = Qt.formatDateTime(new Date(), "HH:mm")
        root.weatherOk = true
        root.weatherError = ""
    }

    Component.onCompleted: {
        refreshWeather()
    }

    // ---- 系统指标采集 ----
    property Process monitorProc: Process {
        id: monitorProc
        command: ["sh", Quickshell.shellDir + "/scripts/monitor.sh"]
        running: true
        stdout: SplitParser {
            onRead: data => root.consumeMetrics(data)
        }
        onExited: (exitCode, exitStatus) => {
            monitorRetry.restart()
        }
    }
    property Timer monitorRetry: Timer {
        id: monitorRetry
        interval: 1500
        onTriggered: monitorProc.running = true
    }

    // ---- 亮度监视（300ms）----
    property Process brightProc: Process {
        id: brightProc
        command: ["sh", Quickshell.shellDir + "/scripts/brightness-watch.sh"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                var p = data.trim().split(/\s+/)
                if (p.length < 2) return
                var m = parseFloat(p[1])
                var b = parseFloat(p[0])
                if (m > 0) {
                    root.brightnessMax = m
                    var v = Math.max(0, Math.min(1, b / m))
                    if (!root.brightnessInit || Math.abs(v - root.brightness) > 0.0005) {
                        root.brightness = v
                        root.brightnessInit = true
                    }
                }
            }
        }
        onExited: (exitCode, exitStatus) => brightRetry.restart()
    }
    property Timer brightRetry: Timer {
        id: brightRetry
        interval: 1500
        onTriggered: brightProc.running = true
    }

    // ---- 设置亮度（可打断）----
    property Process setBrightProc: Process {
        id: setBrightProc
        command: ["brightnessctl", "--class=backlight", "set", "50%"]
    }

    // ---- 天气 ----
    property Process weatherProc: Process {
        id: weatherProc
        command: ["sh", Config.scriptDir + "/weather.sh", Settings.weatherCity]
        stdout: StdioCollector {
            onStreamFinished: root.consumeWeather(this.text)
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 && root.weatherUpdated === "") {
                root.weatherOk = false
                root.weatherError = "天气暂不可用"
            }
        }
    }
    property Timer weatherTimer: Timer {
        interval: Math.max(5, Config.weatherIntervalMin) * 60000
        repeat: true
        running: Settings.weatherEnabled
        onTriggered: root.refreshWeather()
    }
}
