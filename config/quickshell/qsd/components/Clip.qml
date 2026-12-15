pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property var items: []

    function refresh() {
        if (listProc.running) return
        listProc.running = true
    }

    function consume(text) {
        var out = []
        var lines = (text || "").split("\n")
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i]
            if (!line) continue
            var tab = line.indexOf("\t")
            if (tab <= 0) continue
            var id = line.substring(0, tab)
            var preview = line.substring(tab + 1)
            var isImage = preview.indexOf("[[ binary data") >= 0
            out.push({ id: id, preview: preview, image: isImage })
            if (out.length >= 100) break
        }
        root.items = out
    }

    function copy(item) {
        if (!item) return
        if (!/^[0-9]+$/.test(item.id)) return
        Quickshell.execDetached(["sh", "-c", "cliphist decode " + item.id + " | wl-copy"])
    }

    function wipe() {
        Quickshell.execDetached(["cliphist", "wipe"])
        root.items = []
    }

    property Process listProc: Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.consume(this.text)
        }
    }
}
