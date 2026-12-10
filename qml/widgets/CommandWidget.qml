// Own command: shows the output of a shell command and runs it again every N seconds (like Argos / BitBar / Kargos). A click runs it at once.
// Feed: sysmon/command.sh with the command as argument (sh -c, at most 30 s, 16 KB, colour codes removed). Same command + interval = one process
// for all instances. The command comes only from your own settings (widgets.json); the output is shown as plain text, never as rich text.
import QtQuick
import QtQuick.Window
import "../core"

Item {
    id: w
    property var style: ({})
    property var props: ({})
    property real innerRadius: 8
    property var palette: ({})

    readonly property real fs: style.font_size || 16
    function s(v) { return v * Math.max(16, fs) / 16; }      // layout: never tighter than at font size 16
    readonly property color cErr: palette.error || "#ff8a80"
    property bool covered: false           // a fullscreen window is in front (WidgetHost)
    readonly property bool live: Window.window !== null && Window.window.visible && !covered
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl("sysmon/").toString().replace("file://", ""))
    readonly property string cmd: String(props.command || "").trim()
    readonly property int every: Math.max(1, Math.min(86400, Number(props.poll_s || 60)))
    readonly property string title: String(props.title || "")

    property string out: ""
    property int rc: 0
    property bool got: false

    Feed {
        id: feed
        key: "command:" + w.every + ":" + w.cmd
        command: ["bash", w.dir + "command.sh", w.cmd]
        interval: w.every * 1000
        active: w.live && w.cmd !== ""
        onGot: text => {
            var nl = text.indexOf("\n");
            w.rc = parseInt(nl < 0 ? text : text.slice(0, nl)) || 0;
            w.out = nl < 0 ? "" : text.slice(nl + 1).replace(/\s+$/, "");
            w.got = true;
        }
    }
    onCmdChanged: { got = false; out = ""; rc = 0; }

    MouseArea { anchors.fill: parent; enabled: w.cmd !== ""; cursorShape: Qt.PointingHandCursor; onClicked: feed.refresh() }

    Item {
        id: head
        visible: w.title !== "" || w.rc !== 0
        width: parent.width; height: visible ? hd.height + w.s(6) : 0
        GText { id: hd; width: parent.width - ex.width - w.s(8); elide: Text.ElideRight; wstyle: w.style; opacity: 0.6; font.bold: true; font.pixelSize: w.fs * 0.68; text: w.title.toUpperCase() }
        GText { id: ex; anchors.right: parent.right; visible: w.rc !== 0; wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.68; color: w.cErr; text: I18n.trf("exit %1", w.rc) }
    }
    GText {
        anchors { left: parent.left; right: parent.right; top: head.bottom; bottom: parent.bottom }
        clip: true
        wstyle: w.style
        textFormat: Text.PlainText
        wrapMode: w.props.wrap === true || w.cmd === "" ? Text.Wrap : Text.NoWrap
        elide: w.props.wrap === true ? Text.ElideRight : Text.ElideNone          // too much output: the last line that fits ends in "…" (or it is cut off)
        font.family: w.props.mono === false || w.cmd === "" ? w.style.font : "monospace"
        font.pixelSize: w.fs * Math.max(0.5, Math.min(3, Number(w.props.text_scale || 0.9)))
        lineHeight: 1.1
        opacity: w.cmd === "" || !w.got ? 0.6 : 1
        text: w.cmd === "" ? I18n.tr("Type a command in this widget's settings (e.g. date or uptime -p).") : (!w.got ? "…" : (w.out === "" ? I18n.tr("(no output)") : w.out))
    }
}
