pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
    id: root

    property bool dnd: false
    property var popups: []       // 当前显示为 toast 的通知（最新在前）
    property var history: []      // 通知中心保留的历史（最新在前）

    function receive(n) {
        if (!n) return
        var item = n
        // 保持对象存活，否则通知在回调结束后即被销毁
        item.tracked = true
        item.closed.connect(function(reason) {
            root.removeFromLists(item)
        })
        if (!item.transient) {
            var h = root.history.slice(0)
            h.unshift(item)
            if (h.length > 60) {
                var old = h.pop()
                try { if (old.tracked) old.dismiss() } catch (e) {}
            }
            root.history = h
        }
        // 重载后由旧一代重新发送的通知：只恢复到历史，不再弹 toast
        if (item.lastGeneration) return
        if (root.dnd || UiState.notifOpen) return
        var p = root.popups.slice(0)
        p.unshift(item)
        if (p.length > 4) {
            var dropped = p.pop()
            if (dropped.transient) {
                try { dropped.dismiss() } catch (e) {}
            }
        }
        root.popups = p
    }

    function removeFromLists(n) {
        root.popups = root.popups.filter(function(x) { return x !== n })
        root.history = root.history.filter(function(x) { return x !== n })
    }

    // 点击关闭 / 按钮关闭
    function remove(n) {
        if (!n) return
        root.removeFromLists(n)
        try { if (n.tracked) n.dismiss() } catch (e) {}
    }

    // toast 超时：普通通知保留在历史中，仅移除 toast
    function removePopup(n) {
        root.popups = root.popups.filter(function(x) { return x !== n })
    }
    function toastTimeout(n) {
        if (!n) return
        if (n.transient) root.remove(n)
        else root.removePopup(n)
    }

    function popupTimeout(n) {
        if (!n) return 5000
        if (n.urgency === NotificationUrgency.Critical) return 8000
        if (n.expireTimeout > 0) return Math.max(2500, Math.min(15000, n.expireTimeout * 1000))
        return 5000
    }

    function invokeAction(n, action) {
        if (!n || !action) return
        try { action.invoke() } catch (e) {}
        if (!n.resident) root.remove(n)
    }

    function clearAll() {
        var list = root.history.slice(0).concat(root.popups.slice(0))
        root.popups = []
        root.history = []
        for (var i = 0; i < list.length; i++) {
            try { if (list[i].tracked) list[i].dismiss() } catch (e) {}
        }
    }

    property NotificationServer server: NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        actionIconsSupported: false
        imageSupported: true
        inlineReplySupported: false
        persistenceSupported: true
        onNotification: n => root.receive(n)
    }
}
