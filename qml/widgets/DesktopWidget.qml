// One desktop widget as a layer-shell surface BELOW all windows.
// Namespaces: "widgetdeck" (frosted: Hyprland blurs it through the layerrule) and "widgetdeck-liquid"
// (liquid glass draws its own blur; like the MacShell widget layer it needs no layerrule - a blur rule would
// also blur the soft shadow band around the glass).
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../core"

PanelWindow {
    id: win
    required property string inst                 // "<widget id>|<monitor key>": one window per widget AND monitor it is shown on
    required property var store
    required property var theme
    required property var backend
    required property var wall                    // Wallpaper.qml (all monitors)
    required property var mons                    // Monitors.qml
    property string ns: "widgetdeck"

    readonly property string wid: inst.split("|")[0]
    readonly property string monKey: inst.substring(inst.indexOf("|") + 1)
    readonly property var rec: mons.byKey(monKey)          // null once the monitor is gone: the shell destroys this window in the same moment
    readonly property size screenSize: rec ? Qt.size(rec.w, rec.h) : Qt.size(2560, 1600)
    // the glass of this widget refracts the picture of ITS monitor
    MonitorWall { id: monWall; wall: win.wall; key: win.monKey; name: win.rec ? win.rec.name : "" }

    // Sharp on every scale: with a fractional scale (1.25, 1.5 ...) a window whose position or size is not a whole number of PHYSICAL pixels is
    // resampled by the compositor and looks soft. So the geometry used for drawing is rounded to the smallest logical step that is a whole number
    // of physical pixels (1.25 -> 4, 1.5 -> 2, 1.75 -> 4, whole scales -> 1). The stored layout is not changed; the shift is at most half a step.
    readonly property real monScale: rec && rec.scale > 0 ? rec.scale : 1
    readonly property int snapStep: {
        for (var n = 1; n <= 6; n++) { var v = n * win.monScale; if (Math.abs(v - Math.round(v)) < 0.03) return n; }
        return 1;
    }
    function snap(v) { return Math.round(v / win.snapStep) * win.snapStep; }
    readonly property var cfg: {
        store.geomRev; store.mons;
        var c = store.cfgFor(wid, monKey) || ({ id: wid, type: "blank", x: 0, y: 0, w: 10, h: 10, style: {}, props: {} });
        if (win.snapStep === 1) return c;
        return Object.assign({}, c, { x: win.snap(c.x), y: win.snap(c.y), w: Math.max(win.snapStep, win.snap(c.w)), h: Math.max(win.snapStep, win.snap(c.h)) });
    }
    readonly property real pad: Math.max(win.snapStep, win.snap(56))

    screen: rec ? rec.screen : null
    property bool recreate: false                  // true for a moment: the layer surface is destroyed and created again (see the scale check below)
    visible: rec !== null && !recreate
    color: "transparent"
    anchors { left: true; top: true }
    margins { left: win.cfg.x - win.pad; top: win.cfg.y - win.pad }
    implicitWidth: win.cfg.w + 2 * win.pad
    implicitHeight: win.cfg.h + 2 * win.pad
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: win.ns
    // only while a widget asks for it (to-do list: after a click into its text field) the surface takes the keyboard. Hyprland does not hand it over
    // for a click that happened before the surface asked, so the focus grab fetches it; the widget gives it back itself.
    readonly property bool wantsKeys: host.contentItem !== null && host.contentItem.wantsKeyboard === true
    WlrLayershell.keyboardFocus: win.wantsKeys ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    HyprlandFocusGrab { id: grab; windows: [win]; onCleared: if (win.wantsKeys) host.contentItem.release() }
    onWantsKeysChanged: if (wantsKeys) Qt.callLater(function () { grab.active = win.wantsKeys; }); else grab.active = false
    mask: Region { item: win.aside ? null : host }

    // Self-healing: a layer surface that was created while the monitor still had another scale (right after boot or login, resume from suspend) can keep that
    // scale. Its buffer is then drawn too big or too small (a factor of 1.4 for 1.75 vs 1.25). The window's real pixel ratio is compared with the scale Hyprland
    // reports; if they differ twice in a row, the surface is created again, which gives it the current scale. At most 3 times per window.
    property int scaleBad: 0
    property int rebuilds: 0
    Timer {
        interval: 3000; repeat: true; running: win.visible && win.rec !== null && win.rec.hyprId >= 0
        onTriggered: {
            var dpr = win.devicePixelRatio, sc = win.rec ? win.rec.scale : 0;
            if (dpr > 0 && sc > 0 && Math.abs(dpr - sc) > 0.03) win.scaleBad++; else win.scaleBad = 0;
            if (win.scaleBad >= 2 && win.rebuilds >= 3) { if (!win.mons.gaveUp) win.mons.requestRestart(); win.scaleBad = 0; }       // the surfaces keep the wrong scale: a fresh process
            else if (win.scaleBad >= 2) {
                console.log("[widgetdeck] " + win.wid + ": window scale " + dpr + " but monitor scale " + sc + " - creating the surface again");
                win.scaleBad = 0; win.rebuilds++; win.recreate = true; rebuildTimer.restart();
            }
        }
    }
    Timer { id: rebuildTimer; interval: 400; onTriggered: win.recreate = false }

    // A real fullscreen window (not a maximised one: gaps and the bar still show the desktop) on the workspace this monitor shows hides every widget:
    // `covered` pauses their animations and polling. Delayed, so a short fullscreen flash does not restart everything.
    readonly property bool fullscreenAbove: {
        var mons = Hyprland.monitors.values, name = win.rec ? win.rec.name : "", i;
        for (i = 0; i < mons.length; i++) if (mons[i].name === name) {
            var ws = mons[i].activeWorkspace;
            return !!ws && ws.hasFullscreen && ws.toplevels.values.some(function (t) { return t.wayland !== null && t.wayland.fullscreen; });
        }
        return false;
    }
    property bool covered: false
    onFullscreenAboveChanged: if (fullscreenAbove) coverTimer.restart(); else { coverTimer.stop(); covered = false; }
    Timer { id: coverTimer; interval: 1500; onTriggered: win.covered = true }

    // another widget of this monitor is on stage (lyrics as word art): this one fades out, takes no clicks and comes back afterwards
    readonly property bool wantsStage: host.contentItem !== null && host.contentItem.onStage === true
    onWantsStageChanged: store.setStage(monKey, wid, wantsStage)
    Component.onDestruction: store.setStage(monKey, wid, false)
    readonly property bool aside: store.stageOpen && store.stage[monKey] !== undefined && store.stage[monKey] !== wid

    WidgetHost {
        id: host
        opacity: win.aside ? 0 : 1
        enabled: !win.aside
        Behavior on opacity { NumberAnimation { duration: 380; easing.type: Easing.InOutQuad } }
        x: win.pad; y: win.pad
        store: win.store; theme: win.theme; cfg: win.cfg
        backend: win.backend; wall: monWall
        screenSize: win.screenSize
        padPx: win.pad
        covered: win.covered
    }
}
