// One word of the "Word art" lyrics: letters -> texture -> core/wordart.frag. Where it is and what it looks like comes from outside (Kinetic.js).
import QtQuick

Item {
    id: kw
    property string text: ""
    property string family: ""
    property string look: "plain"              // bold (dark sides) | slab (a box behind it) | ghost (almost transparent) | plain
    property real size: 40                      // font size in px at scale 1
    property var p: null                        // Kinetic.pose()
    property var before: p                      // the same a moment earlier: the way in between is the motion blur
    property color face: "white"
    property color deep: "black"
    property real stageW: 1                     // width of the widget (the words fade out at its left and right border)
    property int side: 1                        // the sides show on the right (1) or on the left (-1)

    readonly property bool slab: look === "slab"
    readonly property bool ghost: look === "ghost"
    readonly property real m: Math.ceil(size * 0.42 + Math.abs(p.bend) * 1.3)          // room for sides, curve and blur
    readonly property color white: "#ffffff"
    readonly property color grey: "#8a8a8a"
    function blend(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1); }

    visible: p.a > 0.004
    opacity: p.a
    x: p.x; y: p.y
    transform: [Scale { xScale: kw.p.sx; yScale: kw.p.sy }, Rotation { angle: kw.p.rot }]

    Item {
        id: sheet
        width: letters.width + 2 * kw.m; height: letters.height + 2 * kw.m
        x: -width / 2; y: -height / 2
        visible: !WordArt.ready
        Text {
            id: letters
            x: kw.m; y: kw.m
            text: kw.text; textFormat: Text.PlainText
            font.family: kw.family; font.pixelSize: Math.max(4, Math.round(kw.size)); font.weight: Font.Bold
            font.letterSpacing: Math.round(kw.p.track * kw.size * 4) / 4
            renderType: Text.QtRendering
            // white for the shader, which gives it its colour
            color: WordArt.ready ? kw.white : kw.face
            style: WordArt.ready ? Text.Normal : Text.Raised; styleColor: kw.deep
        }
    }
    ShaderEffectSource { id: sheetTexture; sourceItem: WordArt.ready ? sheet : null; mipmap: true; smooth: true; visible: false }
    ShaderEffect {
        visible: WordArt.ready
        x: sheet.x; y: sheet.y; width: sheet.width; height: sheet.height
        fragmentShader: WordArt.ready ? WordArt.url : ""
        readonly property real depth: kw.size * (kw.look === "bold" ? 0.062 : (kw.slab ? 0.03 : (kw.ghost ? 0.028 : 0.045)))
        // movement on the screen -> into the turned and scaled word; at most half a letter, that is all the margin holds
        readonly property vector2d way: {
            var a = -kw.p.rot * Math.PI / 180, dx = (kw.p.x - kw.before.x) * 0.9, dy = (kw.p.y - kw.before.y) * 0.9;
            var x = (dx * Math.cos(a) - dy * Math.sin(a)) / Math.max(0.2, kw.p.sx), y = (dx * Math.sin(a) + dy * Math.cos(a)) / Math.max(0.2, kw.p.sy);
            // slow travel (the camera, the wave) stays sharp, only quick moves smear
            var l = Math.sqrt(x * x + y * y), len = Math.min(kw.size * 0.5, l - kw.size * 0.07);
            return len > 0 ? Qt.vector2d(x * len / l, y * len / l) : Qt.vector2d(0, 0);
        }
        property var src: sheetTexture
        property real wipe: kw.p.wipe
        property real soft: kw.size * 0.28
        property real skew: kw.p.skew
        property vector2d itemSize: Qt.vector2d(width, height)
        property vector2d extrude: Qt.vector2d(kw.side * depth * 0.75, depth)
        property vector2d blur: way
        property vector4d inner: Qt.vector4d(kw.m, kw.m, kw.m + letters.width, kw.m + letters.height)
        property vector4d bend: Qt.vector4d(kw.p.bend, kw.p.k, kw.p.phase, 0)
        property vector4d border: Qt.vector4d(kw.p.x - width / 2 * kw.p.sx, kw.p.sx, kw.stageW, kw.stageW * 0.1)
        property color lit: kw.slab ? "#f7f5f3" : (kw.ghost ? Qt.alpha(kw.blend(kw.face, kw.white, 0.35), 0.72) : kw.face)
        property color dim: kw.slab ? "#52ffffff" : (kw.look === "bold" ? kw.blend(kw.deep, kw.face, 0.3) : Qt.alpha(kw.blend(kw.face, kw.grey, 0.6), kw.ghost ? 0.4 : 0.5))
        // the sides of a slab belong to the box, so they are darker than the box itself
        property color side: kw.slab ? Qt.darker(kw.deep, 1.45) : (kw.ghost ? Qt.alpha(kw.deep, 0.62) : (kw.look === "bold" ? kw.deep : Qt.alpha(kw.deep, 0.78)))
        property color box: kw.slab ? kw.deep : "transparent"
        property vector4d boxPad: Qt.vector4d(kw.size * 0.17, -kw.size * 0.03, 0, 0)
    }
}
