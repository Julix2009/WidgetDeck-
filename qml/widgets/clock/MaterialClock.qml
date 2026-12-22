// Heavy round digits, hours above minutes, the two colours crossed like a chess board.
import QtQuick
import "../../core"

Item {
    id: m
    required property var w
    readonly property color cFg: w.tstyle.fg || "#f2f4f8"
    readonly property color cAcc: w.tstyle.accent || "#8ab4ff"
    readonly property string family: Fonts.resolveRound(w.tstyle.font)
    // room for the widest digit: fonts differ (the 4 of a wide font would overlap its neighbour)
    FontMetrics { id: fm; font.family: m.family; font.weight: m.w.weight(Font.Black); font.pixelSize: 100 }
    readonly property real cell: { var f = fm.font, r = 0.64; for (var i = 0; i < 10; i++) r = Math.max(r, fm.advanceWidth(String(i)) / 100); return r; }
    readonly property real px: Math.max(10, Math.min(height / 1.8, width / (2 * cell + 0.12))) * w.grow
    readonly property string hh: w.fmt(w.now, w.use12h ? "%I" : "%H")
    readonly property string mm: w.fmt(w.now, "%M")

    component Digit: ClockText {
        width: m.px * m.cell; height: m.px * 0.82
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        clock: m.w; base: Font.Black; wstyle: m.w.tstyle; family: m.family; px: m.px
    }
    Grid {
        anchors.centerIn: parent
        columns: 2
        Digit { text: m.hh.charAt(0); color: m.cFg }
        Digit { text: m.hh.charAt(1); color: m.cAcc }
        Digit { text: m.mm.charAt(0); color: m.cAcc }
        Digit { text: m.mm.charAt(1); color: m.cFg }
    }
}
