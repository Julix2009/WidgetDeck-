// Monitor discovery: every connected, active, non-mirrored monitor with a STABLE key.
//   key  = make + model + serial (when the monitor reports a serial), else its description, else the connector name; two monitors that would get
//          the same key (identical models without serial) are told apart by the connector ("<key>@dp-1"). The connector alone is never the identity:
//          DP-1 can be another monitor after a restart.
//   data = Quickshell.screens (live, logical size) + `hyprctl -j monitors` (make, model, serial, position, scale, rotation, refresh rate,
//          reserved areas). Plug / unplug is noticed through Quickshell.screens and Hyprland's monitor events, debounced, no restart needed.
// Mirrored monitors count as one (the mirror is left out); disabled monitors do not exist for Hyprland and are therefore ignored.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQml
import "MonitorModel.js" as MM

Scope {
    id: mon
    property string preferredPrimary: ""          // config "monitors.primary" (a key); empty = automatic
    property var list: []                         // records, see rebuild()
    readonly property string primaryKey: {
        for (var i = 0; i < list.length; i++) if (list[i].key === preferredPrimary) return list[i].key;
        for (var j = 0; j < list.length; j++) if (list[j].x === 0 && list[j].y === 0) return list[j].key;
        return list.length > 0 ? list[0].key : "";
    }
    readonly property bool multi: list.length > 1
    property bool ready: false                    // the first hyprctl answer (or a timeout) has been processed
    property var hypr: []                         // last parsed `hyprctl -j monitors`
    property int rev: 0

    function byKey(k) { for (var i = 0; i < list.length; i++) if (list[i].key === k) return list[i]; return null; }
    function byName(n) { for (var i = 0; i < list.length; i++) if (list[i].name === n) return list[i]; return null; }
    function focused() { var f = Hyprland.focusedMonitor; return f ? byName(f.name) : null; }
    function at(x, y) { for (var i = 0; i < list.length; i++) { var m = list[i]; if (x >= m.x && x < m.x + m.w && y >= m.y && y < m.y + m.h) return m; } return null; }

    function rebuild() {
        var screens = Quickshell.screens, out = [], i, j;
        for (i = 0; i < screens.length; i++) {
            var s = screens[i], h = null;
            for (j = 0; j < hypr.length; j++) if (hypr[j].name === s.name) h = hypr[j];
            if (h && h.mirrorOf && h.mirrorOf !== "none" && String(h.mirrorOf) !== "-1") continue;      // a mirror shows what another monitor shows
            if (h && h.disabled) continue;
            var res = (h && h.reserved) ? h.reserved : [0, 0, 0, 0];                                     // left, top, right, bottom
            var W = s.width, H = s.height;
            var r = {
                key: "", base: MM.baseKey(h, s.name), name: s.name, screen: s, hyprId: h ? h.id : -1,
                make: h ? (h.make || "") : "", model: h ? (h.model || "") : (s.model || ""), serialKnown: !!(h && h.serial && String(h.serial) !== "0"),
                description: h ? (h.description || "") : "",
                x: h ? h.x : s.x, y: h ? h.y : s.y, w: W, h: H,
                pw: h ? h.width : W, ph: h ? h.height : H, scale: h ? h.scale : 1, refresh: h ? Math.round(h.refreshRate * 100) / 100 : 0,
                transform: h ? (h.transform || 0) : 0, vertical: H > W,
                reserved: res, area: Qt.rect(res[0], res[1], Math.max(100, W - res[0] - res[2]), Math.max(100, H - res[1] - res[3]))
            };
            out.push(r);
        }
        var keys = MM.uniqueKeys(out);
        for (i = 0; i < out.length; i++) out[i].key = keys[i];
        out.sort(function (a, b) { return a.x !== b.x ? a.x - b.x : a.y - b.y; });
        // A change of the monitor set / size / scale is only taken over once it has stayed the same for a moment (settle timer). Right after resume from
        // suspend (or while a monitor is reconfigured) Quickshell and Hyprland briefly report half-updated data (e.g. another size under the same
        // monitor); acting on it would re-express the saved layout against a wrong area and leave the widgets at a wrong size.
        // Plausibility: Quickshell's screen size (logical) must match what Hyprland says (pixels / scale). Right after boot Qt can keep a stale screen
        // (e.g. 1463x914 = a scale of 1.75) while the monitor already runs at 1.25: every window is then drawn too big and a saved layout would be
        // re-expressed against the wrong area. Such data is never published; if it stays that way the daemon restarts itself (selfRestart).
        var bad = false;
        for (i = 0; i < out.length; i++) {
            var rm = out[i];
            if (rm.hyprId < 0 || !(rm.scale > 0) || !(rm.pw > 0)) continue;
            var lw = (rm.transform % 2 === 1) ? rm.ph : rm.pw, lh = (rm.transform % 2 === 1) ? rm.pw : rm.ph;
            if (Math.abs(rm.w - lw / rm.scale) > 3 || Math.abs(rm.h - lh / rm.scale) > 3) bad = true;
        }
        mon.inconsistent = bad;
        if (!bad) mon.gaveUp = false;
        if (bad && !mon.gaveUp) return;
        var sig = JSON.stringify(out.map(function (m) { return [m.key, m.name, m.x, m.y, m.w, m.h, m.pw, m.ph, m.scale, m.transform]; }));
        if (list.length > 0 && out.length > 0 && sig !== mon.sigPublished) {
            if (sig !== mon.sigPending) { mon.sigPending = sig; settle.restart(); return; }
            if (settle.running) return;                                   // the same data again, but not stable for long enough yet
        }
        mon.sigPending = ""; mon.sigPublished = sig;
        // Compare screen identity separately. The usable area is derived from size and reserved edges.
        var fields = function (key, value) { return key === "screen" || key === "area" ? undefined : value; };
        if (out.length === list.length && out.every(function (m, n) {
            var previous = list[n];
            return m.screen === previous.screen && JSON.stringify(m, fields) === JSON.stringify(previous, fields);
        })) return;
        list = out;
        rev++;
    }
    property bool inconsistent: false             // Quickshell's screen data contradicts hyprctl (see rebuild)
    property bool gaveUp: false                   // restarting did not help twice: publish what there is
    // The screen data contradicts hyprctl for 8 s -> restart the daemon (a fresh process sees the settled compositor). Right after boot this can take
    // several tries: at most 8 restarts within 10 minutes, at least 25 s apart. Only after that the data is used as it is.
    Timer { interval: 10000; repeat: true; running: mon.inconsistent && !mon.gaveUp; onTriggered: mon.requestRestart() }
    function requestRestart() { if (!restartProc.running) restartProc.running = true; }       // also asked for by a window whose scale stays wrong (DesktopWidget)
    Process {
        id: restartProc
        command: ["sh", "-c", `d="\${XDG_CACHE_HOME:-$HOME/.cache}/widgetdeck"; f="$d/self-restart"; mkdir -p "$d"; now=$(date +%s); last=0; n=0
            [ -f "$f" ] && read -r last n < "$f"
            [ $((now - \${last:-0})) -gt 600 ] && n=0
            [ "\${n:-0}" -ge 8 ] && exit 3
            [ $((now - \${last:-0})) -lt 25 ] && exit 4
            echo "$now $((n + 1))" > "$f"
            wd=$(command -v widgetdeck 2>/dev/null || echo "$HOME/.local/bin/widgetdeck"); [ -x "$wd" ] || wd=/usr/bin/widgetdeck
            setsid sh -c 'sleep 1; exec "$0" restart' "$wd" >/dev/null 2>&1 &
            exit 0`]
        onExited: (code, status) => {
            if (code === 3) { console.log("[widgetdeck] the screen data still contradicts Hyprland after 8 restarts - using it as it is"); mon.gaveUp = true; mon.rebuild(); }
            else if (code === 0) console.log("[widgetdeck] the screen data or a window scale contradicts Hyprland - restarting WidgetDeck");
        }
    }
    property string sigPending: ""
    property string sigPublished: ""
    Timer { id: settle; interval: 2000; onTriggered: { mon.refresh(); } }       // after 2 s ask again: unchanged data = a real change

    function refresh() { debounce.restart(); }
    Timer { id: debounce; interval: 250; onTriggered: { if (!proc.running) proc.running = true; else again.restart(); } }
    Timer { id: again; interval: 400; onTriggered: debounce.restart() }
    Process {
        id: proc
        command: ["hyprctl", "-j", "monitors"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { var a = JSON.parse(text); if (Array.isArray(a)) mon.hypr = a; } catch (e) { }
                mon.ready = true;
                mon.rebuild();
            }
        }
        onExited: (code, status) => { if (code !== 0) { mon.ready = true; mon.rebuild(); } }      // no hyprctl: Quickshell's own data is all there is
    }
    // a mode / scale / position change of a monitor that stays connected: its screen object changes (and hyprctl is asked again)
    Instantiator {
        model: Quickshell.screens
        delegate: QtObject {
            required property var modelData
            property var conn: Connections {
                target: modelData
                function onWidthChanged() { mon.refresh(); }
                function onHeightChanged() { mon.refresh(); }
                function onXChanged() { mon.refresh(); }
                function onYChanged() { mon.refresh(); }
                function onDevicePixelRatioChanged() { mon.refresh(); }
            }
        }
    }
    Timer { interval: 15000; repeat: true; running: true; onTriggered: mon.refresh() }          // safety net: rotation / refresh rate changes carry no event
    // plug / unplug / mode change
    Connections { target: Quickshell; function onScreensChanged() { mon.rebuild(); mon.refresh(); } }
    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            var n = ev.name;
            if (n === "monitoradded" || n === "monitoraddedv2" || n === "monitorremoved" || n === "monitorremovedv2" || n === "configreloaded") mon.refresh();
        }
    }
    Component.onCompleted: { rebuild(); refresh(); }
    Timer { interval: 1500; running: !mon.ready; onTriggered: { mon.ready = true; mon.rebuild(); } }
}
