import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Quickshell.Io
import "../core"
import "../core/Defaults.js" as D

Item {
    id: w
    property var style: ({})
    property var props: ({})
    property real innerRadius: 8
    property var levels: []                 // 0..1 per bar
    property bool missing: false            // cava is not installed
    readonly property int n: Math.max(2, Math.round(props.bars))
    readonly property int fps: Math.max(10, Math.min(60, Number(props.fps || 30)))        // frames per second of cava = redraws per second (every frame repaints the widget)
    property bool covered: false           // a fullscreen window is in front (WidgetHost)
    readonly property bool live: Window.window !== null && Window.window.visible && !covered

    function mix(c1, c2, t) {
        var a = D.hexRgb(c1), b = D.hexRgb(c2);
        return Qt.rgba(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, 1);
    }
    function colorAt(i) { return props.gradient ? mix(style.accent, props.color2, i / Math.max(1, n - 1)) : style.accent; }

    // cava prints one line per frame: "12;40;7;..." (0..1000)
    readonly property string conf: "[general]\nbars = " + n + "\nframerate = " + fps + "\nsleep_timer = 5\n[input]\nmethod = pipewire\nsource = " + String(props.source || "auto").replace(/[\r\n]+/g, " ")
        + "\n[output]\nmethod = raw\nraw_target = /dev/stdout\ndata_format = ascii\nascii_max_range = 1000\nbar_delimiter = 59\nframe_delimiter = 10\n[smoothing]\nnoise_reduction = 70\n"
    Feed {                                                  // one cava for every visualizer with the same settings
        id: cava
        key: "cava:" + w.conf
        // without cava: one "missing" line; the stream then ends and Feeds starts it again with a growing pause (3 s ... 1 min)
        command: ["sh", "-c", "command -v cava >/dev/null 2>&1 || { echo missing; exit 0; }; f=$(mktemp \"${XDG_RUNTIME_DIR:-/tmp}/widgetdeck-cava.XXXXXX\"); printf '%s' \"$1\" > \"$f\"; (sleep 5; rm -f \"$f\") >/dev/null 2>&1 & exec cava -p \"$f\"", "sh", w.conf]
        interval: 0
        active: w.live                                      // no cava process while the widget is not on screen
        onGot: line => {
            if (line === "missing") { w.missing = true; return; }
            w.missing = false;
            var a = line.split(";"), out = [], changed = false;
            for (var i = 0; i < a.length; i++) { if (a[i] === "") continue; out.push(parseInt(a[i]) / 1000); }
            var old = w.levels;
            if (out.length === old.length) { for (var j = 0; j < out.length; j++) if (out[j] !== old[j]) { changed = true; break; } }
            else changed = true;
            if (changed) w.levels = out;       // silence = identical frames: nothing to redraw
        }
    }

    readonly property real slot: width / n
    readonly property real barW: slot * (1 - props.gap)

    // bars / mirrored bars
    Item {
        id: bars
        anchors.fill: parent
        visible: w.props.design !== "line" && w.props.design !== "circle"
        Repeater {
            model: bars.visible ? w.n : 0
            delegate: Rectangle {
                required property int index
                readonly property real v: Math.max(0, Math.min(1, w.levels[index] || 0))
                readonly property real bh: Math.max(w.barW, v * w.height)
                x: index * w.slot + (w.slot - w.barW) / 2
                width: w.barW; height: bh; radius: w.barW / 2
                y: w.props.design === "mirror" ? (w.height - bh) / 2 : w.height - bh
                color: w.colorAt(index)
            }
        }
    }
    // circle: the bars stand outward around a ring, the spectrum mirrored left / right (bass at the top, treble at the bottom), so it is symmetric
    Item {
        id: ring
        anchors.fill: parent
        visible: w.props.design === "circle"
        readonly property int m: 2 * w.n
        readonly property real big: Math.min(width, height) / 2 - 2
        readonly property real r0: big * 0.46                                    // radius of the ring the bars start on
        readonly property real len: big - r0                                     // longest bar
        readonly property real bw: Math.max(1.5, 2 * Math.PI * r0 / m * (1 - w.props.gap))
        Rectangle {                                                              // the ring itself (stays visible in silence)
            x: ring.width / 2 - width / 2; y: ring.height / 2 - height / 2
            width: 2 * ring.r0 - ring.bw; height: width; radius: width / 2
            color: "transparent"; border.width: Math.max(1, ring.bw * 0.45); border.color: w.style.accent; opacity: 0.35
        }
        Repeater {
            model: ring.visible ? ring.m : 0
            delegate: Rectangle {
                required property int index
                readonly property int li: index < w.n ? index : ring.m - 1 - index
                readonly property real v: Math.max(0, Math.min(1, w.levels[li] || 0))
                readonly property real bh: Math.max(ring.bw, v * ring.len)
                x: ring.width / 2 - ring.bw / 2; y: ring.height / 2 - ring.r0 - bh
                width: ring.bw; height: bh; radius: ring.bw / 2
                color: w.colorAt(li)
                antialiasing: true
                transform: Rotation { origin.x: ring.bw / 2; origin.y: ring.r0 + bh; angle: (index + 0.5) * 360 / ring.m }
            }
        }
    }
    // line
    Shape {
        id: line
        anchors.fill: parent
        visible: w.props.design === "line"
        layer.enabled: visible
        layer.samples: 4
        ShapePath {
            strokeColor: w.style.accent
            strokeWidth: Math.max(2, w.style.font_size * 0.2)
            fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathPolyline {
                path: {
                    if (!line.visible) return [];
                    var pts = [], step = w.width / Math.max(1, w.n - 1);
                    for (var i = 0; i < w.n; i++) pts.push(Qt.point(i * step, w.height - Math.max(0.02, w.levels[i] || 0) * (w.height - 4) - 2));
                    return pts;
                }
            }
        }
    }
    GText {
        anchors.centerIn: parent
        width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
        visible: w.missing
        wstyle: w.style; opacity: 0.7; font.pixelSize: (w.style.font_size || 16) * 0.85
        text: I18n.tr("cava is not installed (package cava).")
    }
}
