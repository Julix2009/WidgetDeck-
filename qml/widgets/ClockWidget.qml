import QtQuick
import "../core"
import "../core/Defaults.js" as D
import "Registry.js" as R
import "clock"

Item {
    id: w
    property var style: ({})
    property var props: ({})
    property real innerRadius: 8
    property date now: new Date()
    property var appConfig: ({})          // config.json (WidgetHost): time_format auto|24h|12h
    property var palette: ({})
    // ───────────── clock styles ─────────────
    // the card styles sit on glass; every other style (Registry.js: freeForms) is a free shape or free text on the wallpaper (no container, unless "Glass behind it" is on)
    readonly property string face: w.props.design || "digital"
    readonly property bool forcePlain: D.plainDesign(R.TYPES.clock, props)       // WidgetHost: draw no glass
    // free on the wallpaper: the fine dark shadow of Liquid Glass keeps the text readable on any picture
    readonly property var tstyle: Object.assign({}, style, forcePlain ? { mode: "liquid", lead: false } : { lead: false })
    readonly property var faces: ({ flower: "FlowerClock.qml", poster: "PosterClock.qml", card: "CardClock.qml", stacked: "StackedClock.qml", ring: "DayRingClock.qml", pixel: "PixelClock.qml",
        split: "SplitClock.qml", chip: "ChipClock.qml", hands: "HandsClock.qml", minimal: "MinimalClock.qml", material: "MaterialClock.qml", material_hands: "MaterialHandsClock.qml" })
    // "Thickness" (-5 thin … 0 as designed … 5 thick). Relative, because the designs start from different weights; at 0 every design looks as before
    readonly property real thickness: Math.max(-1, Math.min(1, (Number(w.props.thickness) || 0) / 5))
    readonly property real thicker: Math.max(0, thickness)
    // font weight: thinner = down to 100, thicker = up to 900
    function weight(base) { return Math.round(base + (thickness < 0 ? thickness * (base - 100) : thickness * (900 - base))); }
    readonly property real sharp: Math.max(1, Number(style.ui_scale) || 1)      // pictures (layers, canvas) get more pixels when the widget is zoomed
    readonly property real strokeScale: 1 + thickness * (thickness < 0 ? 0.6 : 1)      // width of the hands
    // empty format in the widget props = follow the global setting (24 h / 12 h / the system locale)
    readonly property bool use12h: {
        var t = appConfig && appConfig.time_format ? appConfig.time_format : "auto";
        if (t === "12h") return true;
        if (t === "24h") return false;
        return /[aA]/.test(Qt.locale().timeFormat(Locale.ShortFormat).replace(/'[^']*'/g, ""));
    }
    readonly property string timeFmt: w.props.time_pattern ? w.props.time_pattern : (use12h ? "%I:%M %p" : "%H:%M")
    function dateText(d) { return w.props.date_pattern ? fmt(d, w.props.date_pattern) : Qt.locale().toString(d, Qt.locale().dateFormat(Locale.LongFormat)); }

    // strftime subset: %H %M %S %I %p %d %e %m %y %Y %A %a %B %b %j %%
    function pad(n) { return (n < 10 ? "0" : "") + n; }
    function fmt(d, f) {
        var L = Qt.locale();
        return String(f).replace(/%([HMSIpdemyYAaBbj%])/g, function (m, c) {
            switch (c) {
            case "H": return pad(d.getHours());
            case "M": return pad(d.getMinutes());
            case "S": return pad(d.getSeconds());
            case "I": return pad(d.getHours() % 12 === 0 ? 12 : d.getHours() % 12);
            case "p": return d.getHours() < 12 ? "AM" : "PM";
            case "d": return pad(d.getDate());
            case "e": return String(d.getDate());
            case "m": return pad(d.getMonth() + 1);
            case "y": return pad(d.getFullYear() % 100);
            case "Y": return String(d.getFullYear());
            case "A": return L.dayName(d.getDay(), Locale.LongFormat);
            case "a": return L.dayName(d.getDay(), Locale.ShortFormat);
            case "B": return L.monthName(d.getMonth(), Locale.LongFormat);
            case "b": return L.monthName(d.getMonth(), Locale.ShortFormat);
            case "j": return String(Math.round((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) - Date.UTC(d.getFullYear(), 0, 0)) / 86400000));
            default: return "%";
            }
        });
    }
    function hAlign(a) { return a === "center" ? Text.AlignHCenter : (a === "end" ? Text.AlignRight : Text.AlignLeft); }

    // redraw only when something shown can change: every second with seconds, else when the minute turns. The timer itself stays short, so the
    // time is right again at once after standby (a timer does not run while the computer sleeps)
    property bool covered: false           // a fullscreen window is in front (WidgetHost)
    readonly property bool live: Window.window !== null && Window.window.visible && !covered
    readonly property bool needsSeconds: (timeFmt + (props.date_pattern || "")).indexOf("%S") >= 0
        || (face === "flower" && (props.show_seconds !== false || props.spin === true)) || (["pixel", "chip", "hands", "minimal", "material_hands"].indexOf(face) >= 0 && props.show_seconds !== false)
    Timer {
        interval: w.needsSeconds ? 500 : 1000; running: w.live; repeat: true; triggeredOnStart: true
        onTriggered: {
            var d = new Date();
            if (w.needsSeconds || Math.floor(d.getTime() / 60000) !== Math.floor(w.now.getTime() / 60000)) w.now = d;
        }
    }

    Loader {
        id: faceLoader
        anchors.fill: parent
        function load() {
            var file = w.faces[w.face];
            if (file === undefined) source = "";
            else setSource("clock/" + file, { w: w });
        }
        Component.onCompleted: load()
        Connections { target: w; function onFaceChanged() { faceLoader.load(); } }
    }
    Column {
        visible: w.face === "digital" || w.faces[w.face] === undefined
        width: parent.width
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        TextMetrics { id: tm; font.family: Fonts.resolve(w.style.font); font.weight: w.weight(Font.Bold); font.pixelSize: 100; text: digits.text }
        ClockText {
            id: digits
            clock: w
            width: parent.width
            wstyle: w.style
            text: w.timeFmt === "" ? "" : w.fmt(w.now, w.timeFmt)
            // as big as set (the box grows with the thickness: Registry.js), but never bigger than the box
            px: Math.max(8, Math.min(w.style.font_size * w.props.time_scale * (1 + w.thicker * 0.75), 100 * w.width / Math.max(1, tm.advanceWidth), w.height - (w.props.show_date ? w.style.font_size * 1.3 : 0)))
            horizontalAlignment: w.hAlign(w.props.align)
        }
        GText {
            width: parent.width
            visible: w.props.show_date
            wstyle: w.style
            opacity: 0.65
            text: w.dateText(w.now)
            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 8         // a long date gets smaller instead of leaving the box
            horizontalAlignment: w.hAlign(w.props.align)
        }
    }
}
