import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

Flickable {
    id: page
    clip: true
    contentWidth: width
    contentHeight: col.implicitHeight + 10
    boundsBehavior: Flickable.StopAtBounds

    readonly property var sinkAudio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property var sourceAudio: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.audio : null
    readonly property real vol: sinkAudio ? Math.max(0, Math.min(1, sinkAudio.volume)) : 0
    readonly property bool volMuted: sinkAudio ? sinkAudio.muted : false
    readonly property real micVol: sourceAudio ? Math.max(0, Math.min(1, sourceAudio.volume)) : 0
    readonly property bool micMuted: sourceAudio ? sourceAudio.muted : false
    readonly property string volGlyph: volMuted ? "󰖁" : (vol <= 0.33 ? "󰕿" : (vol <= 0.66 ? "󰖀" : "󰕾"))
    readonly property int currentSinkId: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.id : -1
    readonly property int currentSourceId: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.id : -1

    readonly property var sinkNodes: {
        var r = Pipewire.ready
        var ns = Pipewire.nodes ? (Pipewire.nodes.values || []) : []
        var out = []
        for (var i = 0; i < ns.length; i++) {
            var n = ns[i]
            if (n && n.isSink && n.audio && !n.isStream) out.push(n)
        }
        return out
    }
    readonly property var sourceNodes: {
        var r = Pipewire.ready
        var ns = Pipewire.nodes ? (Pipewire.nodes.values || []) : []
        var out = []
        for (var i = 0; i < ns.length; i++) {
            var n = ns[i]
            if (n && !n.isSink && n.audio && !n.isStream && (n.name || "").indexOf(".monitor") < 0) out.push(n)
        }
        return out
    }
    // 正在播放音频的应用流（单应用独立混音）
    readonly property var appStreams: {
        var r = Pipewire.ready
        var ns = Pipewire.nodes ? (Pipewire.nodes.values || []) : []
        var out = []
        for (var i = 0; i < ns.length; i++) {
            var n = ns[i]
            if (n && n.isStream && n.audio) out.push(n)
        }
        return out
    }

    // 跟踪应用流属性使 volume/muted 可实时读写
    PwObjectTracker {
        objects: page.appStreams
    }

    function setDefaultSink(id) {
        Quickshell.execDetached(["wpctl", "set-default", String(id)])
    }
    function setDefaultSource(id) {
        Quickshell.execDetached(["wpctl", "set-default", String(id)])
    }
    function nodeLabel(n) {
        if (!n) return ""
        if (n.description && n.description !== "") return n.description
        if (n.nickname && n.nickname !== "") return n.nickname
        return n.name || ("节点 " + n.id)
    }
    function streamLabel(n) {
        if (!n) return ""
        var p = n.properties || {}
        var app = p["application.name"] || n.nickname || n.name || ("应用 #" + n.id)
        var media = p["media.name"] || ""
        if (media !== "" && media !== app) return app + " · " + media
        return app
    }

    ColumnLayout {
        id: col
        width: page.width
        spacing: 10

        // ---------- 应用独立音量混音器 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: "应用混音器（独立音量控制）"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
                Text {
                    text: page.appStreams.length + " 个活动流"
                    color: Theme.muted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }

            Column {
                visible: page.appStreams.length > 0
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: page.appStreams
                    delegate: ColumnLayout {
                        id: stRow
                        required property var modelData
                        readonly property var au: modelData ? modelData.audio : null
                        readonly property real v: au ? Math.max(0, Math.min(1, au.volume)) : 0
                        readonly property bool m: au ? au.muted : false

                        width: parent.width
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text {
                                text: ""
                                color: stRow.m ? Theme.muted : Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                            }
                            Text {
                                Layout.fillWidth: true
                                text: page.streamLabel(stRow.modelData)
                                color: stRow.m ? Theme.muted : Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                            Text {
                                text: stRow.m ? "静音" : Math.round(stRow.v * 100) + "%"
                                color: stRow.m ? Theme.muted : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                Layout.preferredWidth: 40
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Slider {
                                Layout.fillWidth: true
                                value: stRow.v
                                fillColor: stRow.m ? Theme.muted : Theme.accent
                                onMoved: (val) => { if (stRow.au) stRow.au.volume = val }
                            }
                            Rectangle {
                                width: 26; height: 26; radius: 7
                                color: stMuteMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : Theme.alpha(Theme.text, 0.04)
                                Text {
                                    anchors.centerIn: parent
                                    text: stRow.m ? "󰖁" : "󰕾"
                                    color: stRow.m ? Theme.red : Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                }
                                MouseArea {
                                    id: stMuteMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (stRow.au) stRow.au.muted = !stRow.au.muted
                                }
                            }
                        }
                    }
                }
            }

            Text {
                visible: page.appStreams.length === 0
                text: "当前没有正在发声的应用（播放音乐/视频/语音时会自动出现）"
                color: Theme.muted
                font.family: Theme.fontMono
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        // ---------- 输出音量与设备 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "默认输出设备"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: page.volGlyph
                    color: page.volMuted ? Theme.muted : Theme.blue
                    font.family: Theme.fontMono
                    font.pixelSize: 16
                    Layout.preferredWidth: 24
                    horizontalAlignment: Text.AlignHCenter
                }
                Slider {
                    Layout.fillWidth: true
                    value: page.vol
                    fillColor: Theme.blue
                    onMoved: (v) => { if (page.sinkAudio) page.sinkAudio.volume = v }
                }
                Text {
                    text: page.volMuted ? "静音" : Math.round(page.vol * 100) + "%"
                    color: page.volMuted ? Theme.muted : Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    Layout.preferredWidth: 46
                    horizontalAlignment: Text.AlignRight
                }
                Rectangle {
                    width: 28; height: 28; radius: 8
                    color: muteOutMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : Theme.alpha(Theme.text, 0.04)
                    Text {
                        anchors.centerIn: parent
                        text: page.volMuted ? "󰖁" : "󰕾"
                        color: page.volMuted ? Theme.red : Theme.blue
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: muteOutMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (page.sinkAudio) page.sinkAudio.muted = !page.sinkAudio.muted
                    }
                }
            }

            Column {
                Layout.fillWidth: true
                spacing: 4
                Repeater {
                    model: page.sinkNodes
                    delegate: Rectangle {
                        id: devRow
                        required property var modelData
                        width: parent.width
                        height: 36
                        radius: 10
                        color: page.currentSinkId === devRow.modelData.id
                            ? Theme.alpha(Theme.accent, 0.14)
                            : (devMa.containsMouse ? Theme.alpha(Theme.text, 0.06) : Theme.alpha(Theme.text, 0.03))
                        border.width: 1
                        border.color: page.currentSinkId === devRow.modelData.id ? Theme.alpha(Theme.accent, 0.45) : Theme.borderSoft

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8
                            Text {
                                text: "󰕾"
                                color: page.currentSinkId === devRow.modelData.id ? Theme.accent : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                            }
                            Text {
                                Layout.fillWidth: true
                                text: page.nodeLabel(devRow.modelData)
                                color: Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                            Text {
                                visible: page.currentSinkId === devRow.modelData.id
                                text: "使用中"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                        MouseArea {
                            id: devMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.setDefaultSink(devRow.modelData.id)
                        }
                    }
                }
            }
        }

        // ---------- 输入音量与麦克风 ----------
        Card {
            Layout.fillWidth: true
            pad: 14
            spacing: 8

            Text {
                text: "默认输入（麦克风）"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: page.micMuted ? "" : ""
                    color: page.micMuted ? Theme.muted : Theme.teal
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    Layout.preferredWidth: 24
                    horizontalAlignment: Text.AlignHCenter
                }
                Slider {
                    Layout.fillWidth: true
                    value: page.micVol
                    fillColor: Theme.teal
                    onMoved: (v) => { if (page.sourceAudio) page.sourceAudio.volume = v }
                }
                Text {
                    text: page.micMuted ? "静音" : Math.round(page.micVol * 100) + "%"
                    color: page.micMuted ? Theme.muted : Theme.text
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    Layout.preferredWidth: 46
                    horizontalAlignment: Text.AlignRight
                }
                Rectangle {
                    width: 28; height: 28; radius: 8
                    color: muteInMa.containsMouse ? Theme.alpha(Theme.text, 0.10) : Theme.alpha(Theme.text, 0.04)
                    Text {
                        anchors.centerIn: parent
                        text: page.micMuted ? "" : ""
                        color: page.micMuted ? Theme.red : Theme.teal
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: muteInMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (page.sourceAudio) page.sourceAudio.muted = !page.sourceAudio.muted
                    }
                }
            }

            Column {
                Layout.fillWidth: true
                spacing: 4
                Repeater {
                    model: page.sourceNodes
                    delegate: Rectangle {
                        id: srcRow
                        required property var modelData
                        width: parent.width
                        height: 36
                        radius: 10
                        color: page.currentSourceId === srcRow.modelData.id
                            ? Theme.alpha(Theme.accent, 0.14)
                            : (srcMa.containsMouse ? Theme.alpha(Theme.text, 0.06) : Theme.alpha(Theme.text, 0.03))
                        border.width: 1
                        border.color: page.currentSourceId === srcRow.modelData.id ? Theme.alpha(Theme.accent, 0.45) : Theme.borderSoft

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8
                            Text {
                                text: ""
                                color: page.currentSourceId === srcRow.modelData.id ? Theme.accent : Theme.textDim
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                            }
                            Text {
                                Layout.fillWidth: true
                                text: page.nodeLabel(srcRow.modelData)
                                color: Theme.text
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                            Text {
                                visible: page.currentSourceId === srcRow.modelData.id
                                text: "使用中"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }
                        MouseArea {
                            id: srcMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.setDefaultSource(srcRow.modelData.id)
                        }
                    }
                }
            }
        }

        ActionPill {
            Layout.fillWidth: true
            text: "打开 pavucontrol（完整 PipeWire 路由配置）"
            onClicked: Quickshell.execDetached(["pavucontrol"])
        }
    }
}
