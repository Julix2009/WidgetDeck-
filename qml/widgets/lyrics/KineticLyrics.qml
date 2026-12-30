// "Word art" design of the lyrics widget: the line being sung as big, solid letters in the colours of the wallpaper, every line in another scene
// (Kinetic.js has the choreography, KineticWord.qml draws a word). Nothing is on the wallpaper while the music is paused.
import QtQuick
import Quickshell
import "../../core"
import "Kinetic.js" as K

Item {
    id: art
    required property var lyrics                // LyricsWidget: player, lines, title, props, style, live ...
    readonly property var w: lyrics
    readonly property var props: w.props
    readonly property bool demo: w.demo         // library, design tiles and builder: a line of our own that runs in a loop

    // ───────────── text ─────────────
    readonly property var demoLines: [{ t: 0.4, text: I18n.tr("Every word") }, { t: 2.6, text: I18n.tr("finds its own way") }, { t: 5.6, text: I18n.tr("across your screen") }, { t: 9, text: "" }]
    readonly property var lines: demo ? demoLines : w.lines
    readonly property int seed: K.hash(demo ? "demo" : w.artist + "|" + w.title)
    readonly property real speed: K.pace(lines)
    readonly property var scenes: K.scenes(lines, seed, props.scene)

    // ───────────── clock ─────────────
    // The player is only asked twice a second (its answers jump a little); in between the time runs on with the frames.
    property real now: -1
    property real since: 0
    property real rest: 0
    readonly property bool singing: demo || (w.playing && w.liveKey !== "")
    readonly property bool shown: singing && (lines.length > 0 || card.wanted)
    function ask() { return w.heard(); }
    FrameAnimation {
        running: art.w.live && art.singing
        onRunningChanged: if (running) { art.rest = 0; art.since = 0; if (!art.demo) art.now = art.ask(); }
        onTriggered: {
            // no frames for a while (the widget was behind a window): ask at once instead of showing an old line first
            if (frameTime > 0.25 && !art.demo) { art.rest = 0; art.since = 0; art.now = art.ask(); return; }
            art.rest += Math.min(0.25, frameTime);
            if (art.rest < 0.0125) return;                       // 60 to 80 steps a second are enough on a 144 or 240 Hz monitor
            var t = art.now + art.rest * (art.demo || !art.w.player ? 1 : (art.w.player.rate || 1));
            art.since += art.rest; art.rest = 0;
            if (art.demo) t = t > 9.6 ? 0 : t;
            else if (art.since > 0.5) {
                var real = art.ask(), off = real - t;
                art.since = 0;
                t = Math.abs(off) > 0.35 ? real : t + off * 0.25;
            }
            art.now = t;
        }
    }
    Connections { target: art.w; function onTrackKeyChanged() { if (!art.demo) art.now = art.ask(); } }
    readonly property int cur: {                // the line on stage (words show up a moment before they are sung)
        var l = lines, p = now + 0.24, lo = 0, hi = l.length - 1, r = -1;
        while (lo <= hi) { var mid = (lo + hi) >> 1; if (l[mid].t <= p) { r = mid; lo = mid + 1; } else hi = mid - 1; }
        return r;
    }

    // ───────────── colours ─────────────
    ColorQuantizer { id: quant; source: art.props.colors === "theme" ? "" : art.w.wallUrl; depth: 3; rescaleSize: 64 }
    readonly property var tones: K.letterColors(props.colors !== "theme" && quant.colors.length > 0 ? quant.colors : [w.style.accent ? Qt.color(w.style.accent) : Qt.color("#8ab4ff")])
    property color face: Qt.hsla(tones.face[0], tones.face[1], tones.face[2], 1)
    property color deep: Qt.hsla(tones.deep[0], tones.deep[1], tones.deep[2], 1)
    Behavior on face { ColorAnimation { duration: 700 } }
    Behavior on deep { ColorAnimation { duration: 700 } }

    readonly property string family: w.style.font ? Fonts.resolve(w.style.font) : Fonts.first(["Lexend", "Readex Pro"], Fonts.round)
    FontMetrics { id: fm; font.family: art.family; font.pixelSize: 100; font.weight: Font.Bold }
    readonly property var box: { fm.font; return { w: width, h: height, scale: Math.max(0.5, Number(props.text_scale || 1.3) / 1.3), measure: function (t) { return fm.advanceWidth(t) / 100; } }; }

    // ───────────── stage ─────────────
    Item {
        id: stage
        anchors.fill: parent
        opacity: art.shown ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

        // two slots: the line on stage and the one that is leaving; a new line always goes into the slot of the one that is gone
        Repeater {
            model: 2
            delegate: Item {
                id: slot
                required property int index
                readonly property int line: art.cur < 0 ? -1 : (art.cur % 2 === index ? art.cur : art.cur - 1)
                readonly property var set: line >= 0 && line < art.lines.length && art.scenes[line] && art.width > 0
                    ? K.stage(K.timing(art.lines, line, art.speed), art.scenes[line], art.box, art.seed, line) : null
                Repeater {
                    model: slot.set ? slot.set.words.length : 0
                    delegate: KineticWord {
                        id: word
                        required property int index
                        readonly property var d: slot.set && index < slot.set.words.length ? slot.set.words[index] : ({ text: "", size: 10, look: "plain", dir: 1 })
                        text: d.text; size: d.size; look: d.look; side: d.dir
                        family: art.family; face: art.face; deep: art.deep; stageW: art.width
                        p: slot.set && index < slot.set.words.length ? K.pose(slot.set, index, art.now) : art.nowhere
                        before: visible && slot.set && index < slot.set.words.length ? K.pose(slot.set, index, art.now - 0.022) : p
                    }
                }
                Repeater {
                    model: slot.set && slot.set.scene === "build" ? slot.set.words.length - 1 : 0
                    delegate: GText {
                        required property int index
                        readonly property var c: slot.set && index < slot.set.words.length ? K.caption(slot.set, index, art.now) : art.nowhere
                        visible: c.a > 0.004; opacity: c.a
                        x: c.x - width / 2; y: c.y - height / 2
                        wstyle: ({ mode: "liquid", font: art.family }); shrink: 1
                        color: Qt.tint(art.face, "#a0ffffff")
                        font.pixelSize: slot.set ? Math.max(4, slot.set.small) : 10; font.bold: true
                        text: slot.set && index < slot.set.words.length ? slot.set.words[index].text : ""
                    }
                }
            }
        }

        // title and artist when a song begins
        Item {
            id: card
            readonly property real until: art.lines.length > 0 ? Math.min(5, art.lines[0].t - 0.4) : 5
            readonly property bool wanted: !art.demo && art.props.title_card !== false && art.w.title !== "" && art.now >= 0 && art.now < until + 0.4
            readonly property real a: wanted ? K.unit((art.now - 0.1) / 0.4) * K.unit((until + 0.3 - art.now) / 0.35) : 0
            readonly property real size: Math.min(art.height * 0.24, art.width * 0.8 / Math.max(1, art.box.measure(art.w.title)))
            KineticWord {
                text: card.wanted ? art.w.title : ""; size: Math.max(6, card.size); look: "plain"; family: art.family; face: art.face; deep: art.deep; stageW: art.width
                p: Object.assign({}, art.nowhere, { x: art.width / 2, y: art.height / 2 - card.size * 0.3 + (1 - card.a) * card.size * 0.15, a: card.a, wipe: 1 })
                before: p
            }
            KineticWord {
                text: card.wanted ? art.w.artist : ""; size: Math.max(5, Math.min(card.size * 0.45, art.width * 0.7 / Math.max(1, art.box.measure(art.w.artist))))
                look: "ghost"; family: art.family; face: art.face; deep: art.deep; stageW: art.width
                p: Object.assign({}, art.nowhere, { x: art.width / 2, y: art.height / 2 + card.size * 0.55, a: card.a, wipe: 1 })
                before: p
            }
        }
    }
    readonly property var nowhere: ({ x: 0, y: 0, sx: 1, sy: 1, rot: 0, a: 0, skew: 0, track: 0, wipe: 0, bend: 0, k: 1, phase: 0 })
}
