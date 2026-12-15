import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: win
    property var screenInfo

    screen: screenInfo
    anchors { top: true; left: true; right: true }
    margins {
        top: 118
        left: Math.max(0, Math.round(((screenInfo ? screenInfo.width : 1920) - 680) / 2))
        right: Math.max(0, Math.round(((screenInfo ? screenInfo.width : 1920) - 680) / 2))
    }
    implicitHeight: 520
    color: "transparent"

    WlrLayershell.namespace: "qs-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    visible: UiState.launcherOpen

    property string query: ""
    property int selected: 0
    property var apps: DesktopEntries.applications.values
    property var results: filterApps(query, apps)

    function norm(s) {
        return (s || "").toLowerCase()
    }
    function filterApps(q, list) {
        var out = []
        var tokens = q.toLowerCase().trim().split(/\s+/)
        if (tokens.length === 1 && tokens[0] === "") tokens = []
        for (var i = 0; i < list.length; i++) {
            var e = list[i]
            if (!e || e.noDisplay || !e.name) continue
            var hay = norm(e.name + " " + e.genericName + " " + e.comment + " " + e.keywords + " " + e.categories + " " + e.id)
            var ok = true
            for (var t = 0; t < tokens.length; t++) {
                if (hay.indexOf(tokens[t]) < 0) { ok = false; break }
            }
            if (!ok) continue
            out.push(e)
        }
        if (tokens.length > 0) {
            var qn = tokens[0]
            out.sort(function(a, b) {
                var an = norm(a.name), bn = norm(b.name)
                var ap = an.indexOf(qn) === 0 ? 0 : 1
                var bp = bn.indexOf(qn) === 0 ? 0 : 1
                if (ap !== bp) return ap - bp
                return an.length - bn.length
            })
        } else {
            out.sort(function(a, b) { return norm(a.name) < norm(b.name) ? -1 : 1 })
        }
        return out.slice(0, 60)
    }

    function launch(entry) {
        if (!entry) return
        UiState.closeAll()
        try { entry.execute() } catch (e) { console.warn("qsd launcher:", e) }
    }
    function move(delta) {
        if (results.length === 0) return
        selected = (selected + delta + results.length) % results.length
        list.positionViewAtIndex(selected, ListView.Contain)
    }

    property bool shown: false
    function startOpen() {
        shown = false
        query = ""
        selected = 0
        input.text = ""
        openTimer.restart()
    }

    onVisibleChanged: {
        if (visible) startOpen()
        else shown = false
    }
    Component.onCompleted: {
        if (visible) startOpen()
    }

    Timer {
        id: openTimer
        interval: 20
        onTriggered: {
            win.shown = true
            input.forceActiveFocus()
            list.positionViewAtIndex(0, ListView.Beginning)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Theme.glassStrong
        border.color: Theme.border
        border.width: 1
        opacity: win.shown ? 1 : 0
        scale: win.shown ? 1 : 0.96
        transformOrigin: Item.Top
        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 28
            anchors.rightMargin: 28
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
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // ----- 搜索栏 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Text {
                    text: ""
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 18
                    Layout.alignment: Qt.AlignVCenter
                }
                TextInput {
                    id: input
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 17
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.ink
                    clip: true
                    onTextChanged: {
                        win.query = text
                        win.selected = 0
                        list.positionViewAtIndex(0, ListView.Beginning)
                    }
                    onAccepted: win.launch(win.results[win.selected])
                    Keys.onEscapePressed: UiState.closeAll()
                    Keys.onDownPressed: win.move(1)
                    Keys.onUpPressed: win.move(-1)
                    Keys.onTabPressed: win.move(1)
                    Text {
                        visible: input.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: "搜索应用…"
                        color: Theme.muted
                        font: input.font
                    }
                }
                Rectangle {
                    visible: input.text !== ""
                    width: 24
                    height: 24
                    radius: 7
                    color: clearMa.containsMouse ? Theme.alpha(Theme.text, 0.12) : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                    MouseArea {
                        id: clearMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            input.text = ""
                            input.forceActiveFocus()
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

            // ----- 结果列表 -----
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: list
                    anchors.fill: parent
                    clip: true
                    model: win.results
                    spacing: 4
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index

                        width: list.width
                        height: 52
                        radius: 10
                        color: index === win.selected
                            ? Theme.alpha(Theme.accent, 0.16)
                            : (rowMa.containsMouse ? Theme.alpha(Theme.text, 0.06) : "transparent")
                        border.width: index === win.selected ? 1 : 0
                        border.color: Theme.alpha(Theme.accent, 0.35)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 12
                            spacing: 12

                            Rectangle {
                                width: 34
                                height: 34
                                radius: 9
                                color: Theme.alpha(Theme.accent, 0.13)
                                Image {
                                    id: appIcon
                                    anchors.centerIn: parent
                                    width: 22
                                    height: 22
                                    source: row.modelData.icon ? Quickshell.iconPath(row.modelData.icon, true) : ""
                                    sourceSize.width: 44
                                    sourceSize.height: 44
                                    fillMode: Image.PreserveAspectFit
                                    visible: status === Image.Ready
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: !appIcon.visible
                                    text: (row.modelData.name || "?").charAt(0).toUpperCase()
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 15
                                    font.weight: Font.Bold
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: row.modelData.name
                                    color: Theme.text
                                    font.family: Theme.fontMono
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: row.modelData.comment !== ""
                                        ? row.modelData.comment
                                        : (row.modelData.genericName !== "" ? row.modelData.genericName : row.modelData.id)
                                    color: Theme.muted
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            Text {
                                visible: index === win.selected
                                text: "Enter ↵"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: rowMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: win.selected = row.index
                            onClicked: win.launch(row.modelData)
                        }
                    }
                }

                // 空状态
                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    visible: win.results.length === 0
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: ""
                        color: Theme.alpha(Theme.muted, 0.6)
                        font.family: Theme.fontMono
                        font.pixelSize: 30
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "没有匹配的应用"
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                }
            }

            // ----- 底栏提示 -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "↑↓ 选择 · Enter 启动 · Esc 关闭"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: win.results.length + " 个应用"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }
        }
    }
}
