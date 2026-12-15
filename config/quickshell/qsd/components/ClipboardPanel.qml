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
        top: 140
        left: Math.max(0, Math.round(((screenInfo ? screenInfo.width : 1920) - 660) / 2))
        right: Math.max(0, Math.round(((screenInfo ? screenInfo.width : 1920) - 660) / 2))
    }
    implicitHeight: 500
    color: "transparent"

    WlrLayershell.namespace: "qs-clipboard"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    visible: UiState.clipboardOpen

    property string query: ""
    property int selected: 0
    property var results: filterItems(query, Clip.items)

    function filterItems(q, list) {
        var out = []
        var tokens = q.toLowerCase().trim().split(/\s+/)
        if (tokens.length === 1 && tokens[0] === "") tokens = []
        for (var i = 0; i < list.length; i++) {
            var it = list[i]
            var hay = (it.preview || "").toLowerCase()
            var ok = true
            for (var t = 0; t < tokens.length; t++) {
                if (hay.indexOf(tokens[t]) < 0) { ok = false; break }
            }
            if (ok) out.push(it)
        }
        return out
    }

    function itemLabel(item) {
        if (!item) return ""
        if (!item.image) return item.preview
        var s = item.preview.replace(/^\[\[\s*binary data\s*/, "").replace(/\s*\]\]$/, "")
        return "图片 · " + s
    }

    function copySelected() {
        var item = results[selected]
        if (!item) return
        Clip.copy(item)
        UiState.closeAll()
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
        Clip.refresh()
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
        radius: 16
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

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Text {
                    text: ""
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
                    font.pixelSize: 16
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.ink
                    clip: true
                    onTextChanged: {
                        win.query = text
                        win.selected = 0
                        list.positionViewAtIndex(0, ListView.Beginning)
                    }
                    onAccepted: win.copySelected()
                    Keys.onEscapePressed: UiState.closeAll()
                    Keys.onDownPressed: win.move(1)
                    Keys.onUpPressed: win.move(-1)
                    Keys.onTabPressed: win.move(1)
                    Text {
                        visible: input.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: "搜索剪贴板历史…"
                        color: Theme.muted
                        font: input.font
                    }
                }
                Rectangle {
                    visible: Clip.items.length > 0
                    height: 28
                    width: wipeRow.implicitWidth + 18
                    radius: 8
                    color: wipeMa.containsMouse ? Theme.alpha(Theme.red, 0.22) : Theme.alpha(Theme.text, 0.05)
                    border.width: 1
                    border.color: wipeMa.containsMouse ? Theme.alpha(Theme.red, 0.5) : Theme.borderSoft
                    Row {
                        id: wipeRow
                        anchors.centerIn: parent
                        spacing: 5
                        Text {
                            text: ""
                            color: Theme.red
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }
                        Text {
                            text: "清空"
                            color: Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }
                    }
                    MouseArea {
                        id: wipeMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Clip.wipe()
                            input.forceActiveFocus()
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.divider }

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
                        height: 48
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
                            spacing: 10

                            Rectangle {
                                width: 28
                                height: 28
                                radius: 8
                                color: Theme.alpha(Theme.accent, 0.13)
                                Text {
                                    anchors.centerIn: parent
                                    text: row.modelData.image ? "" : ""
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: win.itemLabel(row.modelData)
                                color: Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                maximumLineCount: 1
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
                            onClicked: {
                                win.selected = row.index
                                win.copySelected()
                            }
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    visible: win.results.length === 0
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: ""
                        color: Theme.alpha(Theme.muted, 0.6)
                        font.family: Theme.fontMono
                        font.pixelSize: 30
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Clip.items.length === 0 ? "剪贴板历史为空" : "没有匹配的记录"
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: "↑↓ 选择 · Enter 复制 · Esc 关闭"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: (win.results.length === Clip.items.length ? Clip.items.length : win.results.length + "/" + Clip.items.length) + " 条记录"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }
        }
    }
}
