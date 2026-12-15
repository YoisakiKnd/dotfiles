pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    // ---- 状态（源自 `niri msg --json event-stream`）----
    property var workspaces: []
    property var windows: []
    property int focusedWindowId: -1

    readonly property var focusedWindow: {
        for (var i = 0; i < windows.length; i++) {
            if (windows[i].id === focusedWindowId) return windows[i]
        }
        return null
    }
    readonly property var focusedWorkspace: {
        for (var i = 0; i < workspaces.length; i++) {
            if (workspaces[i].is_focused) return workspaces[i]
        }
        return null
    }

    function shallow(o) {
        var c = {}
        for (var k in o) c[k] = o[k]
        return c
    }

    function workspacesFor(output) {
        var list = []
        for (var i = 0; i < workspaces.length; i++) {
            if (workspaces[i].output === output) list.push(workspaces[i])
        }
        list.sort(function(a, b) { return a.idx - b.idx })
        return list
    }

    function handleLine(line) {
        var t = line.trim()
        if (!t) return
        var ev
        try { ev = JSON.parse(t) } catch (e) { return }
        handleEvent(ev)
    }

    function handleEvent(ev) {
        if (!ev) return
        if (ev.WorkspacesChanged) {
            var ws = (ev.WorkspacesChanged.workspaces || []).slice(0)
            ws.sort(function(a, b) { return a.idx - b.idx })
            root.workspaces = ws
            return
        }
        if (ev.WorkspaceActivated) {
            var actId = ev.WorkspaceActivated.id
            var focused = ev.WorkspaceActivated.focused
            var out = ""
            for (var i = 0; i < root.workspaces.length; i++) {
                if (root.workspaces[i].id === actId) { out = root.workspaces[i].output; break }
            }
            var next = []
            for (var j = 0; j < root.workspaces.length; j++) {
                var w = shallow(root.workspaces[j])
                if (w.output === out) {
                    w.is_active = (w.id === actId)
                    if (focused) w.is_focused = (w.id === actId)
                }
                next.push(w)
            }
            root.workspaces = next
            return
        }
        if (ev.WorkspaceActiveWindowChanged) {
            var evId = ev.WorkspaceActiveWindowChanged.workspace_id
            var aw = ev.WorkspaceActiveWindowChanged.active_window_id
            var wsNext = []
            for (var a = 0; a < root.workspaces.length; a++) {
                var ww = shallow(root.workspaces[a])
                if (ww.id === evId) ww.active_window_id = aw
                wsNext.push(ww)
            }
            root.workspaces = wsNext
            return
        }
        if (ev.WorkspaceUrgencyChanged) {
            var uId = ev.WorkspaceUrgencyChanged.id
            var urgent = ev.WorkspaceUrgencyChanged.urgent
            var wsU = []
            for (var b = 0; b < root.workspaces.length; b++) {
                var wu = shallow(root.workspaces[b])
                if (wu.id === uId) wu.is_urgent = urgent
                wsU.push(wu)
            }
            root.workspaces = wsU
            return
        }
        if (ev.WindowsChanged) {
            applyWindows((ev.WindowsChanged.windows || []).slice(0))
            return
        }
        if (ev.WindowOpenedOrChanged) {
            var win = ev.WindowOpenedOrChanged.window
            if (!win) return
            var found = false
            var list = []
            for (var c = 0; c < root.windows.length; c++) {
                if (root.windows[c].id === win.id) { list.push(win); found = true }
                else list.push(root.windows[c])
            }
            if (!found) list.push(win)
            applyWindows(list)
            return
        }
        if (ev.WindowClosed) {
            var cid = ev.WindowClosed.id
            var rest = []
            for (var d = 0; d < root.windows.length; d++) {
                if (root.windows[d].id !== cid) rest.push(root.windows[d])
            }
            if (root.focusedWindowId === cid) root.focusedWindowId = -1
            root.windows = rest
            return
        }
        if (ev.WindowFocusChanged) {
            var fid = ev.WindowFocusChanged.id
            var nid = (fid === null || fid === undefined) ? -1 : fid
            root.focusedWindowId = nid
            var wf = []
            for (var e = 0; e < root.windows.length; e++) {
                var wc = shallow(root.windows[e])
                wc.is_focused = (wc.id === nid)
                wf.push(wc)
            }
            root.windows = wf
            return
        }
        if (ev.WindowUrgencyChanged) {
            var wid = ev.WindowUrgencyChanged.id
            var wu2 = ev.WindowUrgencyChanged.urgent
            var wl = []
            for (var f = 0; f < root.windows.length; f++) {
                var w2 = shallow(root.windows[f])
                if (w2.id === wid) w2.is_urgent = wu2
                wl.push(w2)
            }
            root.windows = wl
            return
        }
    }

    function applyWindows(list) {
        var fid = -1
        for (var i = 0; i < list.length; i++) {
            if (list[i].is_focused) { fid = list[i].id; break }
        }
        if (fid !== -1 || list.length === 0) root.focusedWindowId = fid
        root.windows = list
    }

    // ---- niri 命令 ----
    function action(args) {
        Quickshell.execDetached(["niri", "msg", "action"].concat(args))
    }
    function focusWorkspace(idx) {
        action(["focus-workspace", String(idx)])
    }
    function closeWindow() {
        action(["close-window"])
    }

    // ---- niri 事件流 ----
    property Process evtProc: Process {
        id: evtProc
        command: ["niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser {
            onRead: data => root.handleLine(data)
        }
        onExited: (exitCode, exitStatus) => {
            retryTimer.restart()
        }
    }

    property Timer retryTimer: Timer {
        id: retryTimer
        interval: 1500
        onTriggered: evtProc.running = true
    }
}
