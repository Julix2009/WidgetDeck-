// Temperatures and fans: CPU / GPU / SSD as rings (or bars) with the value, fan speeds as bars.
// Feed: sysmon/thermals.sh (every 2.5 s, only while the widget is on screen). Sensors are detected from /sys/class/hwmon;
// one that does not exist (no GPU temperature on Intel iGPUs, no fan) is simply not drawn - never a made-up value.
// From the threshold (prop warn_at, default 80 degC) a value turns into the theme's error colour.
import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import Quickshell
import Quickshell.Io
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
    readonly property color cAlt: palette.tertiary || Qt.lighter(cAcc, 1.4)
    readonly property color cErr: palette.error || "#ff8a80"
    property bool covered: false           // a fullscreen window is in front (WidgetHost)
    readonly property bool live: Window.window !== null && Window.window.visible && !covered
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl("sysmon/").toString().replace("file://", ""))

    property var d: ({})
    readonly property real warn: Number(props.warn_at !== undefined ? props.warn_at : 80)
    readonly property var temps: {            // what is there: [{ label, v, col }]
        var a = [];
        if (d.cpu !== undefined && d.cpu !== null) a.push({ label: "CPU", v: d.cpu, col: cAcc });
        if (d.gpu !== undefined && d.gpu !== null) a.push({ label: "GPU", v: d.gpu, col: cAlt });
        var q = d.ssd || [];
        for (var i = 0; i < q.length; i++) if (q[i] !== null) a.push({ label: q.length > 1 ? "SSD " + (i + 1) : "SSD", v: q[i], col: Qt.lighter(cAcc, 1.15) });
        return a;
    }
    readonly property var allFans: props.show_fans === false ? [] : (d.fans || [])
    readonly property bool bars: props.design === "bars"
    // the temperatures come first: only as many fans as fit below them (bars: one row each; rings: room for rings of at least 56 px)
    readonly property real tempMin: temps.length === 0 ? 0 : (bars ? temps.length * s(32) : s(56 + 22 + 8))
    readonly property var fans: allFans.slice(0, Math.max(0, Math.min(allFans.length, Math.floor((height - tempMin + s(6)) / s(26)))))
    // a ring fits the height above the fans AND its share of the width
    readonly property real ringDia: Math.max(s(28), Math.min(s(96), height - fans.length * s(26) - s(34), (width - s(14) * (temps.length - 1)) / Math.max(1, temps.length)))

    Feed {
        id: feed
        key: "thermals:" + Math.round(w.warn)
        command: ["bash", w.dir + "thermals.sh", String(Math.round(w.warn))]
        interval: 0
        active: w.live
        onGot: line => { try { w.d = JSON.parse(line); } catch (e) { } }
    }
    onLiveChanged: if (!live) w.d = ({})

    // ---- temperatures: rings -------------------------------------------------------------------------------------
    Row {
        id: ringRow
        visible: w.props.design !== "bars"
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top }
        spacing: w.s(14)
        Repeater {
            model: !w.bars ? w.temps.length : 0
            delegate: Item {
                id: ring
                required property int index
                readonly property var reading: w.temps[index] || ({ label: "", v: 0, col: w.cAcc })
                readonly property bool hot: reading.v >= w.warn
                readonly property real dia: w.ringDia
                width: dia; height: dia + w.s(22)
                Ring {
                    width: ring.dia; height: ring.dia
                    // Recreating the ring used to snap it to the latest sample.
                    value: Math.max(0.02, Math.min(1, (ring.reading.v - 20) / 80))
                    barColor: ring.hot ? w.cErr : ring.reading.col
                    trackColor: Qt.alpha(w.cFg, 0.13)
                    thickness: ring.dia * 0.09
                    GText { shrink: 1; anchors.centerIn: parent; wstyle: w.style; font.bold: true; font.pixelSize: ring.dia * 0.28; color: ring.hot ? w.cErr : w.style.fg; text: ring.reading.v + "°" }
                }
                GText { y: ring.dia + w.s(2); width: ring.dia; horizontalAlignment: Text.AlignHCenter; wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.78; opacity: ring.hot ? 1 : 0.65; color: ring.hot ? w.cErr : w.style.fg; text: ring.reading.label }
            }
        }
    }
    // ---- temperatures: bars ------------------------------------------------------------------------------------------
    Column {
        visible: w.props.design === "bars"
        anchors { left: parent.left; right: parent.right; top: parent.top }
        spacing: w.s(8)
        Repeater {
            model: w.props.design === "bars" ? w.temps : []
            delegate: Item {
                readonly property bool hot: modelData.v >= w.warn
                width: parent.width; height: w.s(24)
                GText { anchors.verticalCenter: parent.verticalCenter; wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.85; color: parent.hot ? w.cErr : w.style.fg; text: modelData.label }
                Rectangle {
                    anchors { left: parent.left; leftMargin: w.s(64); right: parent.right; rightMargin: w.s(56); verticalCenter: parent.verticalCenter }
                    height: w.s(7); radius: height / 2; color: Qt.alpha(w.cFg, 0.13)
                    Rectangle {
                        height: parent.height; radius: parent.radius
                        width: Math.max(parent.height, parent.width * Math.max(0, Math.min(1, (modelData.v - 20) / 80)))
                        color: parent.parent.hot ? w.cErr : modelData.col
                        Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                    }
                }
                GText { anchors { right: parent.right; verticalCenter: parent.verticalCenter } wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.85; color: parent.hot ? w.cErr : w.style.fg; text: modelData.v + " °C" }
            }
        }
    }

    // ---- fans ----------------------------------------------------------------------------------------------------------
    Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        spacing: w.s(6)
        Repeater {
            model: w.fans
            delegate: Item {
                width: parent.width; height: w.s(20)
                Icon { anchors.verticalCenter: parent.verticalCenter; name: "fan"; width: Math.max(16, w.fs) * 1.1; height: width; color: w.cAcc }
                GText { anchors { left: parent.left; leftMargin: w.s(24); verticalCenter: parent.verticalCenter } wstyle: w.style; font.pixelSize: w.fs * 0.78; text: modelData.label }
                Rectangle {                                         // 0 .. 6000 rpm
                    anchors { left: parent.left; leftMargin: w.s(104); right: parent.right; rightMargin: w.s(70); verticalCenter: parent.verticalCenter }
                    height: w.s(6); radius: height / 2; color: Qt.alpha(w.cFg, 0.13)
                    Rectangle {
                        height: parent.height; radius: parent.radius
                        width: Math.max(parent.height, parent.width * Math.min(1, modelData.rpm / 6000)); color: w.cAcc
                        Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                    }
                }
                GText { anchors { right: parent.right; verticalCenter: parent.verticalCenter } wstyle: w.style; font.bold: true; font.pixelSize: w.fs * 0.78; text: modelData.rpm + " rpm" }
            }
        }
    }

    GText {                                                         // no sensor at all (e.g. a VM)
        anchors.centerIn: parent
        visible: w.temps.length === 0 && w.allFans.length === 0
        wstyle: w.style; opacity: 0.65; text: I18n.tr("No sensors found")
    }
}
