// The big digits of a clock style with the "Thickness" setting: thinner = a lighter weight of the font, thicker = its heaviest weight, and the
// box grows with every step (Registry.js: boxFactor). Set `px` instead of font.pixelSize, `track` instead of font.letterSpacing and `family` instead of font.family.
import QtQuick
import "../../core"

GText {
    id: t
    required property var clock                   // the ClockWidget
    property int base: Font.Bold                  // weight of the design at thickness 0
    property real px: 16
    property real track: 0
    property string family: Fonts.resolve(wstyle.font)
    // thinner with a font that is a single weight ("Inter ExtraBold"): on with its whole family, from that weight down
    readonly property var named: clock.thickness < 0 ? Fonts.named(family) : null
    font.pixelSize: px
    font.letterSpacing: track
    font.family: named ? named.family : family
    font.weight: named ? Math.round(named.weight + clock.thickness * (named.weight - 100)) : clock.weight(base)
}
