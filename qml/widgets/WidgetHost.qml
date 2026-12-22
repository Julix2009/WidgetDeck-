// A widget = glass panel + the widget's QML content. Used by the desktop layer AND by the builder preview.
import QtQuick
import QtQuick.Effects
import "../core"
import "../core/Defaults.js" as D
import "Registry.js" as R

GlassPanel {
    id: host
    required property var store
    required property var theme              // ThemeStore (Matugen palette, colour sources)
    required property var cfg                // layout entry {id,type,x,y,w,h,style,props}
    property alias contentItem: ld.item
    property bool covered: false            // a fullscreen window hides this widget (DesktopWidget): no animation, no polling

    // stable per-widget keys: the cfg object is replaced on every geometry change, these strings do not change - so the style / props /
    // peers bindings below are NOT re-evaluated while the widget is dragged
    readonly property string wid: cfg.id
    readonly property string wtype: cfg.type
    readonly property var noPeers: []
    readonly property var tinfo: { store.rev; return store.typeInfo(wtype); }
    // colours: "theme:<role>" follows the Matugen palette (animated), "#rrggbb" stays as chosen
    style: {
        store.rev;
        var s = theme.resolveStyle(cfg.preview ? store.previewStyle(wtype, cfg.style) : store.styleOf(wid));
        var o = ld.item ? ld.item.tintOverride : undefined;     // a widget may tint the glass (music: cover colours)
        if (o !== undefined) { s.tint_color = o; s.bg = o; }
        return s;
    }
    plain: D.isFreeForm(tinfo, wprops) || (ld.item !== null && ld.item.forcePlain === true)      // "Text only (no glass container)", or a widget that is a free shape (clock styles)
    lightPulse: ld.item && ld.item.lightPulse !== undefined ? ld.item.lightPulse : 0
    readonly property var wprops: { store.rev; return theme.resolveProps(tinfo ? tinfo.props : null, cfg.preview ? store.previewProps(wtype, cfg.props) : store.propsOf(wid)); }
    peers: { store.rev; if (!(style.merge > 0)) return noPeers; store.geomRev; return store.peers(wid); }
    width: cfg.w
    height: cfg.h
    screenX: cfg.x
    screenY: cfg.y

    // "Widget scale". A design that sizes itself to the box (Registry.js: fits) would just fill a smaller virtual box again, so the scale would do
    // nothing: it is laid out in the real box and zoomed from the middle, over the edge if need be. The padding does not take part.
    readonly property real uis: Math.max(0.4, Math.min(3, Number(style.ui_scale) || 1))
    readonly property bool fitted: !!tinfo && !!tinfo.fits && R.whenOk(tinfo.fits, function (k) { return host.wprops[k]; })
    contentPad: Math.round(1.1 * Math.max(16, style.font_size) * (fitted ? 1 : uis))
    // content that may leave its box (zoomed, or thick clock digits: `bleed`): the room it wants around the box, part of the box size; the window leaves that much (padPx)
    readonly property real bleedShare: (fitted ? Math.max(0, uis - 1) / 2 : 0) + (ld.item !== null && ld.item.bleed > 0 ? ld.item.bleed * uis : 0)
    // what takes the pointer: the box, and the content around it
    readonly property Item hitItem: hitArea
    Item { id: hitArea; readonly property real k: host.fitted ? Math.max(1, host.uis) : 1; width: host.width * k; height: host.height * k; x: (host.width - width) / 2; y: (host.height - height) / 2 }
    readonly property real bleedPx: bleedShare > 0 ? Math.max(56, bleedShare * Math.max(width, height)) : 0

    Item {
        id: wrap
        anchors.fill: parent
        anchors.margins: host.contentPad - host.bleedPx        // the layer below cuts at the edge of this item
        // without a box the content stands on the wallpaper: a soft shadow keeps text and lines readable
        // (the layer sits on this unscaled item, so scaled content is still drawn sharp)
        layer.enabled: host.wprops.no_glass === true
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: 0.75; shadowBlur: 0.35; shadowVerticalOffset: 1; autoPaddingEnabled: true }
        Loader {
            id: ld
            // "Widget scale": the content lays itself out in a box of (box size / scale) and is then zoomed by scale. So every distance, text and
            // icon grows or shrinks together, the layout breakpoints (e.g. timetable small / large) follow the virtual size, and nothing can leave the box.
            // Only a design that fits itself to the box (host.fitted) gets the real box.
            readonly property real room: host.fitted ? 1 : host.uis
            x: host.bleedPx; y: host.bleedPx
            width: (host.width - 2 * host.contentPad) / room; height: (host.height - 2 * host.contentPad) / room
            scale: host.uis; transformOrigin: host.fitted ? Item.Center : Item.TopLeft
            opacity: host.panelReady ? 1 : 0           // content appears together with its glass
            Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
            source: host.tinfo ? (host.tinfo.url ? host.tinfo.url : Qt.resolvedUrl(host.tinfo.file)) : ""
        }
    }
    // widgets that declare `particleKind` ("rain" | "snow" | "") get the drops overlay: above the glass, below their content
    overlay: [
        Loader {
            anchors.fill: parent
            active: ld.item !== null && ld.item.particleKind !== undefined && host.liquid
            sourceComponent: GlassDrops { panel: host; kind: ld.item ? ld.item.particleKind : ""; density: ld.item ? ld.item.particleDensity : 1.0 }
        }
    ]
    Binding { target: ld.item; property: "style"; value: host.style; when: ld.item !== null }
    Binding { target: ld.item; property: "props"; value: host.wprops; when: ld.item !== null }
    // widgets that keep a user choice (timetable: view) emit persistRequested(key, value); it is saved into the layout
    Binding { target: ld.item; property: "persistent"; value: true; when: ld.item !== null && ld.item.persistent !== undefined }
    Connections { target: ld.item; ignoreUnknownSignals: true; function onPersistRequested(k, v) { host.store.setProp(host.wid, k, v); } }
    // widgets that change their own entry (quick apps: the app list and the size) need to know which one they are
    Binding { target: ld.item; property: "widgetId"; value: host.wid; when: ld.item !== null && ld.item.widgetId !== undefined && !host.cfg.preview }
    Binding { target: ld.item; property: "innerRadius"; value: host.innerRadius; when: ld.item !== null }
    // widgets that depend on config.json (location, units) re-fetch when it changes
    Binding { target: ld.item; property: "configRev"; value: host.store.dataRev; when: ld.item !== null && ld.item.configRev !== undefined }
    Binding { target: ld.item; property: "appConfig"; value: host.store.config; when: ld.item !== null && ld.item.appConfig !== undefined }
    Binding { target: ld.item; property: "covered"; value: host.covered; when: ld.item !== null && ld.item.covered !== undefined }
    // plugin widgets: every Material role as hex, so no colour codes are needed (property var palette)
    Binding { target: ld.item; property: "palette"; value: host.theme.palette_(); when: ld.item !== null && ld.item.palette !== undefined }
}
