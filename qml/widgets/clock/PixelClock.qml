// Dot-matrix digits (own 5 x 7 font), lit dots in the accent colour, the others faint.
import QtQuick
import "../../core"

Item {
    id: p
    required property var w
    readonly property color cFg: w.tstyle.fg || "#f2f4f8"
    readonly property color cAcc: w.tstyle.accent || "#8ab4ff"
    // each digit: 7 rows of 5 bits, top row first
    readonly property var font5: ({
        "0": [14, 17, 17, 17, 17, 17, 14], "1": [4, 12, 4, 4, 4, 4, 14], "2": [14, 17, 1, 2, 4, 8, 31], "3": [31, 2, 4, 2, 1, 17, 14], "4": [2, 6, 10, 18, 31, 2, 2],
        "5": [31, 16, 30, 1, 1, 17, 14], "6": [6, 8, 16, 30, 17, 17, 14], "7": [31, 1, 2, 4, 8, 8, 8], "8": [14, 17, 17, 14, 17, 17, 14], "9": [14, 17, 17, 15, 1, 2, 12],
        ":": [0, 4, 4, 0, 4, 4, 0]
    })
    readonly property string hm: w.use12h ? w.fmt(w.now, "%I:%M") : w.fmt(w.now, "%H:%M")
    readonly property int cols: hm.length * 5 + (hm.length - 1)               // one empty column between the characters
    readonly property real cell: Math.max(2, Math.min(width / cols, height / (w.props.show_date !== false ? 9.4 : 7)))
    readonly property real dot: 0.78 + w.thickness * (w.thickness < 0 ? 0.42 : 0.92)        // size of a dot, part of a cell (from 1 on the dots grow together)
    readonly property bool blink: w.props.show_seconds !== false && w.now.getSeconds() % 2 === 1

    Column {
        anchors.centerIn: parent
        spacing: p.cell * (0.9 + Math.max(0, p.dot - 1) / 2)
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: p.cell * (1 + Math.max(0, p.dot - 1))           // thick digits move apart, over the edge of the widget if need be
            Repeater {
                model: p.hm.length
                delegate: Item {
                    id: digit
                    required property int index
                    readonly property string ch: p.hm.charAt(index)
                    readonly property var rows: p.font5[ch] || [0, 0, 0, 0, 0, 0, 0]
                    function lit(i) { return ((rows[Math.floor(i / 5)] >> (4 - i % 5)) & 1) === 1; }
                    width: p.cell * 5; height: p.cell * 7
                    Repeater {                                  // a soft dark edge under lit dots: readable on bright wallpapers too (all below the dots: big dots overlap)
                        model: 35
                        delegate: Rectangle {
                            required property int index
                            visible: digit.lit(index); width: p.cell * (p.dot + 0.14); height: width; radius: width * 0.3; color: "#a0000000"
                            x: (index % 5 + 0.5) * p.cell - width / 2; y: (Math.floor(index / 5) + 0.59) * p.cell - height / 2
                        }
                    }
                    Repeater {                                  // the unlit dots
                        model: 35
                        delegate: Rectangle {
                            required property int index
                            visible: !digit.lit(index)
                            width: p.cell * Math.min(1, p.dot); height: width; radius: width * 0.28; color: p.cFg; opacity: 0.09
                            x: (index % 5 + 0.5) * p.cell - width / 2; y: (Math.floor(index / 5) + 0.5) * p.cell - height / 2
                        }
                    }
                    Item {                                      // the lit dots; the dimmed colon as one picture, because big dots overlap
                        readonly property bool dim: digit.ch === ":" && p.blink
                        x: -p.cell; y: -p.cell; width: p.cell * 7; height: p.cell * 9
                        opacity: dim ? 0.25 : 1
                        layer.enabled: dim && p.dot > 1
                        Repeater {
                            model: 35
                            delegate: Rectangle {
                                required property int index
                                visible: digit.lit(index)
                                width: p.cell * p.dot; height: width; radius: width * 0.28; color: digit.ch === ":" ? p.cFg : p.cAcc
                                x: (index % 5 + 1.5) * p.cell - width / 2; y: (Math.floor(index / 5) + 1.5) * p.cell - height / 2
                            }
                        }
                    }
                }
            }
        }
        GText { visible: p.w.props.show_date !== false; anchors.horizontalCenter: parent.horizontalCenter; wstyle: p.w.tstyle; opacity: 0.8; font.bold: true; font.pixelSize: Math.max(10, p.cell * 1.25); font.letterSpacing: p.cell * 0.3; font.capitalization: Font.AllUppercase; text: p.w.fmt(p.w.now, "%a %e %b") }
    }
}
