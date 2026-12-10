// Drives: how full each mounted drive is, as bars (name, percent, free space) or as rings side by side.
// Feed: sysmon/disks.sh (df) every 60 s while the widget is on screen. Network and FUSE drives (rclone, NFS, SMB) only when switched on,
// mount points in "Hide" are left out. A drive above the warning level turns the theme's error colour.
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
    readonly property color cFg: style.fg || "#f2f4f8"
    readonly property color cAcc: style.accent || "#8ab4ff"
    readonly property color cErr: palette.error || "#ff8a80"
    property bool covered: false           // a fullscreen window is in front (WidgetHost)
    readonly property bool live: Window.window !== null && Window.window.visible && !covered
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl("sysmon/").toString().replace("file://", ""))
    readonly property int warnAt: Math.max(50, Math.min(100, Number(props.warn_at || 90)))

    property var raw: []
    readonly property var hidden: String(props.hide === undefined ? "/boot, /efi" : props.hide).split(",").map(function (x) { return x.trim(); }).filter(function (x) { return x !== ""; })
    // FUSE is mostly network / cloud, but not always: NTFS / exFAT sticks ("fuseblk") and encrypted or merged local folders are drives of this computer
    function isNet(fs) { return /^(fuse|nfs|cifs|smb|sshfs|9p|davfs)/.test(fs) && !/^(fuseblk|fuse\.(gocryptfs|cryfs|encfs|securefs|mergerfs|bindfs|ntfs|ntfs-3g|exfat))$/.test(fs); }
    readonly property var drives: raw.filter(function (d) { return w.hidden.indexOf(d.mount) < 0 && (w.props.show_network === true || !w.isNet(d.fs)); })

    function label(m) {
        if (m === "/") return I18n.tr("System");
        if (/^\/home\/[^\/]+$/.test(m) || m === "/home") return I18n.tr("Home");
        var p = m.split("/"); return p[p.length - 1] || m;
    }
    function size(b) {                                       // decimal units, like the drive makers and the file managers
        var u = ["B", "KB", "MB", "GB", "TB", "PB"], i = 0;
        while (b >= 1000 && i < u.length - 1) { b /= 1000; i++; }
        return (b >= 100 || i === 0 ? Math.round(b) : b.toFixed(1)) + " " + u[i];
    }
    function pct(d) { return d.size > 0 ? Math.round(100 * d.used / (d.used + d.avail || d.size)) : 0; }      // like df: of the space users can fill

    Feed {                                                   // shared by all instances
        key: "disks:" + Math.max(10, Number(w.props.poll_s || 60))
        command: ["bash", w.dir + "disks.sh"]
        interval: Math.max(10, Number(w.props.poll_s || 60)) * 1000
        active: w.live
        onGot: text => { try { var a = JSON.parse(text); if (Array.isArray(a)) w.raw = a; } catch (e) { } }
    }

    GText {
        id: head
        wstyle: w.style; opacity: 0.6; font.bold: true; font.pixelSize: w.fs * 0.68
        text: I18n.tr("DRIVES")
    }
    GText {
        anchors.centerIn: parent; visible: w.drives.length === 0
        wstyle: w.style; opacity: 0.6; font.pixelSize: w.fs * 0.85; text: w.raw.length === 0 ? "…" : I18n.tr("No drives to show")
    }

    // bars: one row per drive, the list is clipped when the widget is too low
    Column {
        anchors { left: parent.left; right: parent.right; top: head.bottom; topMargin: w.s(8); bottom: parent.bottom }
        visible: w.props.design !== "rings"
        clip: true
        spacing: w.s(10)
        Repeater {
            model: w.drives
            delegate: Column {
                required property var modelData
                readonly property int p: w.pct(modelData)
                readonly property color c: p >= w.warnAt ? w.cErr : w.cAcc
                width: parent.width; spacing: w.s(4)
                Item {
                    width: parent.width; height: nm.height
                    GText { id: nm; width: parent.width - pc.width - w.s(8); elide: Text.ElideRight; wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.95; text: w.label(modelData.mount) }
                    GText { id: pc; anchors.right: parent.right; wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.95; color: parent.parent.c; text: parent.parent.p + " %" }
                }
                Rectangle {
                    width: parent.width; height: w.s(7); radius: height / 2; color: Qt.alpha(w.cFg, 0.12)
                    Rectangle { width: Math.max(height, parent.width * Math.min(1, parent.parent.p / 100)); height: parent.height; radius: height / 2; color: parent.parent.c }
                }
                GText {
                    width: parent.width; elide: Text.ElideRight; wstyle: w.style; opacity: 0.6; font.pixelSize: w.fs * 0.72
                    text: I18n.trf("%1 free of %2", w.size(modelData.avail), w.size(modelData.size)) + (w.label(modelData.mount) !== modelData.mount ? "  ·  " + modelData.mount : "")
                }
            }
        }
    }

    // rings: side by side, as many as fit
    Row {
        id: rings
        visible: w.props.design === "rings"
        anchors { horizontalCenter: parent.horizontalCenter; top: head.bottom; topMargin: w.s(8) }
        readonly property real cap: w.height - head.height - w.s(8) - w.s(6) - w.fs * 1.6       // room for the ring above its two text lines
        readonly property real d: Math.max(w.s(40), Math.min(cap, (w.width - (w.drives.length - 1) * w.s(14)) / Math.max(1, w.drives.length)))
        readonly property int fit: Math.max(1, Math.floor((w.width + w.s(14)) / (d + w.s(14))))
        spacing: w.s(14)
        Repeater {
            model: w.drives.slice(0, rings.fit)
            delegate: Column {
                required property var modelData
                readonly property int p: w.pct(modelData)
                spacing: w.s(3)
                Item {
                    width: rings.d; height: rings.d
                    Ring { anchors.fill: parent; value: parent.parent.p / 100; trackColor: Qt.alpha(w.cFg, 0.12); barColor: parent.parent.p >= w.warnAt ? w.cErr : w.cAcc; thickness: Math.max(3, width * 0.1) }
                    GText { anchors.centerIn: parent; shrink: 1; wstyle: w.style; font.bold: true; font.pixelSize: Math.max(9, rings.d * 0.22); text: parent.parent.p + "%" }
                }
                GText { width: rings.d; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.8; text: w.label(modelData.mount) }
                GText { width: rings.d; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; wstyle: w.style; opacity: 0.6; font.pixelSize: w.fs * 0.68; text: I18n.trf("%1 free", w.size(modelData.avail)) }
            }
        }
    }
}
