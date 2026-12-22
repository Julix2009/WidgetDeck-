// The big digits of a clock style with the "Thickness" setting. Thinner: a lighter weight of the font. Thicker: the letters are drawn as a shape
// with a round outline, so the heaviest weight of the font is no limit. The letters move apart by the same amount and may grow over the edge of
// the widget. Set `px` instead of font.pixelSize and `track` instead of font.letterSpacing.
import QtQuick
import QtQuick.Shapes
import "../../core"

Item {
    id: t
    required property var clock                   // the ClockWidget
    property int base: Font.Bold                  // weight of the design at thickness 0
    property real px: 16
    property real track: 0
    property alias text: txt.text
    property alias font: txt.font
    property alias color: txt.color
    property alias wstyle: txt.wstyle
    property alias renderType: txt.renderType
    property alias horizontalAlignment: txt.horizontalAlignment
    property alias verticalAlignment: txt.verticalAlignment
    readonly property real fat: clock.fat * px    // width of the outline in px
    readonly property bool thick: fat > 0
    implicitWidth: txt.implicitWidth
    implicitHeight: txt.implicitHeight
    baselineOffset: txt.baselineOffset

    GText {
        id: txt
        anchors.fill: parent
        visible: !t.thick
        font.pixelSize: t.px
        font.weight: t.clock.weight(t.base)
        font.letterSpacing: t.track + t.fat * 1.5
        leftPadding: t.fat * 1.5                  // the spacing after the last letter, on the other side too: centred text stays in the centre
    }
    // PathText puts the top of the ink at y = 0; measured big, so the outline sits exactly on the baseline of the text
    TextMetrics { id: ink; font.family: txt.font.family; font.weight: txt.font.weight; font.pixelSize: 1000; text: t.thick ? outline.letters : "" }
    Item {
        id: outline
        readonly property string letters: txt.font.capitalization === Font.AllUppercase ? txt.text.toUpperCase() : txt.text
        readonly property real room: t.fat * 2 + 4
        readonly property real free: t.width - txt.leftPadding - txt.contentWidth
        visible: t.thick
        x: -room; y: -room; width: t.width + 2 * room; height: t.height + 2 * room
        layer.enabled: t.thick && t.opacity < 1   // fill and outline overlap: see-through text has to be one picture first
        layer.textureSize: Qt.size(width * 2, height * 2)
        layer.smooth: true
        Repeater {
            model: !t.thick || outline.letters === "" ? [] : (txt.wstyle.mode === "liquid" ? [true, false] : [false])                 // true = the fine dark shadow of GText
            delegate: Shape {
                id: o
                required property bool modelData
                readonly property color fill: modelData ? "#73000000" : txt.color
                x: outline.room + txt.leftPadding + (txt.horizontalAlignment === Text.AlignHCenter ? outline.free / 2 : (txt.horizontalAlignment === Text.AlignRight ? outline.free : 0))
                y: outline.room + txt.baselineOffset + ink.tightBoundingRect.y * t.px / 1000 + (modelData ? 1.5 : 0)
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: o.fill; strokeWidth: 2 * t.fat; joinStyle: ShapePath.RoundJoin; capStyle: ShapePath.RoundCap
                    fillColor: o.fill; fillRule: ShapePath.WindingFill
                    PathText { text: outline.letters; font: txt.font }
                }
            }
        }
    }
}
