// Song lyrics of the playing track, in sync: the line that is being sung is bright, the others are dim, and the text scrolls along (like Spotify).
// Source: LRCLIB (lyrics/lyrics.sh, one request per song, cached on disk). Needs an MPRIS player; the position comes from the player.
// Only plain text (no time stamps) found: the text is shown and scrolls along with the song's progress.
import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Services.Mpris
import "../core"
import "lyrics"
import "lyrics/Kinetic.js" as K

Item {
    id: w
    property var style: ({})
    property var props: ({})
    property real innerRadius: 8
    property var palette: ({})

    readonly property real fs: (style.font_size || 16) * Math.max(0.6, Number(props.text_scale || 1.3))
    function s(v) { return v * Math.max(16, style.font_size || 16) / 16; }
    readonly property color cFg: style.fg || "#f2f4f8"
    readonly property color cAcc: style.accent || "#8ab4ff"
    property bool covered: false           // a fullscreen window is in front (WidgetHost)
    readonly property bool live: Window.window !== null && Window.window.visible && !covered
    readonly property string dir: decodeURIComponent(Qt.resolvedUrl("lyrics/").toString().replace("file://", ""))
    readonly property bool kinetic: props.design === "kinetic"            // the design "Word art" (lyrics/KineticLyrics.qml)
    readonly property bool ownShade: kinetic      // WidgetHost: the letters have solid sides, no shadow around them
    property bool inBuilder: false         // set by WidgetHost: the widget stands in the builder, not on the desktop
    property url wallUrl: ""               // set by WidgetHost: the picture behind the widget
    readonly property bool demo: kinetic && (props.demo === true || (inBuilder && !playing))
    readonly property bool onStage: kinetic && props.clear_stage !== false && !inBuilder && art.item !== null && art.item.shown     // the other widgets step aside
    readonly property bool centered: props.align === "center"
    // "text only": no glass behind the text - the text then always gets the fine dark shadow of Liquid Glass, so it stays readable on any wallpaper
    readonly property bool noGlass: props.no_glass === true
    readonly property var tstyle: noGlass ? Object.assign({}, style, { mode: "liquid" }) : style

    // ───────────── player (same rule as the music widget) ─────────────
    readonly property var player: PlayerPick.find(props.player)          // core/PlayerPick.qml: the same choice in music and lyrics
    readonly property bool playing: player !== null && player.playbackState === MprisPlaybackState.Playing
    readonly property string title: player ? String(player.trackTitle || "") : ""
    readonly property string artist: player ? String(player.trackArtist || "") : ""
    readonly property string album: player ? String(player.trackAlbum || "") : ""
    readonly property int secs: (player && player.lengthSupported && player.length > 0) ? Math.round(player.length) : 0
    readonly property string liveKey: title === "" ? "" : (artist + "|" + title + "|" + album + "|" + secs)
    // A player fills in title, artist, album and length one after the other: ask for the lyrics only once the data has stayed the same for a moment
    property string trackKey: ""
    onLiveKeyChanged: { if (liveKey === "") trackKey = ""; else keyTimer.restart(); }
    Timer { id: keyTimer; interval: 700; onTriggered: w.trackKey = w.liveKey }
    Component.onCompleted: trackKey = liveKey

    // ───────────── lyrics ─────────────
    property var d: ({ state: "", synced: "", plain: "", instrumental: false })
    property string dKey: ""                                   // the track the data belongs to (a new song clears the old text at once)
    readonly property bool mine: dKey === trackKey && trackKey === liveKey
    Feed {
        id: lyricsFeed
        key: "lyrics:" + w.trackKey
        command: ["bash", w.dir + "lyrics.sh", w.artist, w.title, w.album, String(w.secs)]
        interval: 6 * 3600 * 1000
        active: w.live && w.trackKey !== ""
        onGot: text => {
            try { var o = JSON.parse(text); if (o && o.state) { w.d = o; w.dKey = w.trackKey; } } catch (e) { }
            w.scheduleRetry();
        }
    }
    // network error (e.g. the WLAN is not up yet after login): try again soon - 30 s, 1 min, 2 min ... at most 10 min - not only after the 6 h interval
    property int retryStep: 0
    function scheduleRetry() {
        if (!mine || d.state !== "error") { retryStep = 0; retryTimer.stop(); return; }
        retryTimer.interval = Math.min(600000, 30000 * Math.pow(2, retryStep));
        retryStep++;
        retryTimer.restart();
    }
    Timer { id: retryTimer; onTriggered: if (w.live && w.trackKey !== "") lyricsFeed.refresh() }
    onTrackKeyChanged: { retryStep = 0; retryTimer.stop(); }
    readonly property string state: !player || liveKey === "" ? "idle" : (!mine ? "loading" : (d.state || "loading"))
    readonly property string plainText: mine && lines.length === 0 && !d.instrumental ? String(d.plain || "").trim() : ""

    // "[mm:ss.xx] text" -> [{ t: seconds, text }] sorted by time; a line with several time tags counts for each; an empty text is an instrumental break
    readonly property var lines: {
        if (!mine || !d.synced) return [];
        var out = [], rows = String(d.synced).split("\n");
        for (var i = 0; i < rows.length; i++) {
            var m = /^((?:\[\d+:\d+(?:[.:]\d+)?\])+)\s*(.*)$/.exec(rows[i]);
            if (!m) continue;
            var tags = m[1].match(/\[\d+:\d+(?:[.:]\d+)?\]/g), text = m[2].trim();
            for (var k = 0; k < tags.length; k++) {
                var t = /\[(\d+):(\d+)(?:[.:](\d+))?\]/.exec(tags[k]);
                out.push({ t: Number(t[1]) * 60 + Number(t[2]) + (t[3] ? Number("0." + t[3]) : 0), text: text });
            }
        }
        out.sort(function (a, b) { return a.t - b.t; });
        return out;
    }

    // The time of the song as you HEAR it: the player's position, less its own head start, less the way to your ear (Bluetooth headphones: about
    // a quarter of a second) and less the setting "Lyrics later" for songs or devices that are still off.
    property real delay: 0                                      // seconds, reported by PipeWire (lyrics/latency.sh)
    Feed {
        key: "audio-latency"; command: ["bash", w.dir + "latency.sh"]
        interval: 10000                                         // a change of the output (headphones on) is noticed soon
        active: w.live && w.playing
        onGot: text => { var ms = Number(text); if (isFinite(ms)) w.delay = ms / 1000; }
    }
    // The Spotify client: when a song runs out by itself, the clock of the next one starts while the old one can still be heard, and stays ahead
    // for the whole song. After a skip or a seek it is right. Kinetic.js lead() tells the two apart from the way the position jumps.
    readonly property bool spotify: player !== null && /\.spotify(\.|$)/.test(player.dbusName)
    property var clock: null
    readonly property real ahead: spotify && clock ? clock.lead : 0
    onPlayerChanged: clock = null
    Timer {
        interval: 400; repeat: true; running: w.spotify && w.playing      // also behind a window: the change of a song must not be missed
        onTriggered: w.clock = K.lead(w.clock, w.player.position, w.player.length, Date.now() / 1000)
    }
    function heard() { return player && player.positionSupported ? Math.max(0, player.position - ahead - delay - Number(props.later || 0)) : 0; }

    property real pos: 0                                        // seconds into the song
    readonly property real speed: K.pace(lines)                 // letters per second
    readonly property bool wordMode: props.word_highlight !== false
    Timer {
        interval: w.wordMode ? 100 : 200; repeat: true; running: !w.kinetic && w.live && w.playing && (w.lines.length > 0 || w.plainText !== "")
        onTriggered: { try { w.player.positionChanged(); } catch (e) { } w.pos = w.heard(); }
    }
    onLinesChanged: pos = heard()
    // the line being sung: the last one that has started (a small head start, so the light comes on as the singer begins)
    readonly property int cur: {
        var l = lines, p = pos + 0.3, lo = 0, hi = l.length - 1, r = -1;
        while (lo <= hi) { var mid = (lo + hi) >> 1; if (l[mid].t <= p) { r = mid; lo = mid + 1; } else hi = mid - 1; }
        return r;
    }

    // Word by word (karaoke): LRCLIB only knows when a LINE starts, so the time of a line is spread over its words by their length and the pace of
    // the song (Kinetic.js) and the words of the line being sung light up one after the other. A sung word is fully bright, a word still to come is dim.
    function esc(t) { return String(t).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }
    function hex2(v) { var h = Math.max(0, Math.min(255, Math.round(v))).toString(16); return h.length < 2 ? "0" + h : h; }
    function wordMarkup(i) {
        var L = lines[i];
        if (!L) return "";
        var base = props.accent_current === true ? cAcc : cFg, rgb = hex2(base.r * 255) + hex2(base.g * 255) + hex2(base.b * 255);
        var words = K.timing(lines, i, speed).words;
        if (words.length === 0) return esc(L.text);
        return words.map(function (x) {
            var p = Math.max(0, Math.min(1, (pos + 0.05 - x.t0) / (x.t1 - x.t0)));
            return '<font color="#' + hex2((0.42 + 0.58 * p) * 255) + rgb + '">' + esc(x.text) + "</font>";
        }).join(" ");
    }

    // ───────────── drawing ─────────────
    Loader { id: art; property Item host: w; anchors.fill: parent; active: w.kinetic; sourceComponent: KineticLyrics { lyrics: art.host } }
    Item {
        id: view
        anchors.fill: parent
        clip: true
        visible: !w.kinetic && w.lines.length > 0

        Column {
            id: col
            width: parent.width
            spacing: w.s(14)
            // keep the current line in the vertical middle (a little above it: the lines to come matter more)
            readonly property Item curItem: rep.count > 0 && w.cur >= 0 ? rep.itemAt(Math.min(w.cur, rep.count - 1)) : null
            y: curItem ? Math.round(view.height * 0.42 - (curItem.y + curItem.height / 2)) : Math.round(view.height * 0.42)
            Behavior on y { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }

            Repeater {
                id: rep
                model: w.lines
                delegate: Item {
                    required property var modelData
                    required property int index
                    width: col.width; height: lineT.implicitHeight
                    readonly property int dist: Math.abs(index - w.cur)
                    readonly property bool on: index === w.cur
                    GText {
                        id: lineT
                        width: parent.width; wrapMode: Text.WordWrap
                        horizontalAlignment: w.centered ? Text.AlignHCenter : Text.AlignLeft
                        wstyle: w.tstyle; font.bold: true; font.pixelSize: w.fs
                        readonly property bool words: parent.on && w.wordMode && modelData.text !== ""
                        textFormat: words ? Text.StyledText : Text.PlainText
                        text: modelData.text === "" ? "♪" : (words ? w.wordMarkup(index) : modelData.text)
                        color: parent.on && w.props.accent_current === true ? w.cAcc : w.cFg
                        opacity: parent.on ? 1.0 : Math.max(w.noGlass ? 0.25 : 0.1, (w.noGlass ? 0.62 : 0.5) - 0.1 * (parent.dist - 1))      // without the glass the dim lines need more light
                        Behavior on opacity { NumberAnimation { duration: 300 } }
                        Behavior on color { ColorAnimation { duration: 300 } }
                    }
                }
            }
        }
    }

    // only plain text: the whole text, scrolled by how far the song is (no time stamps to follow line by line)
    Item {
        id: plainView
        anchors.fill: parent
        clip: true
        visible: !w.kinetic && w.lines.length === 0 && w.plainText !== ""
        readonly property real progress: w.secs > 0 ? Math.max(0, Math.min(1, w.pos / w.secs)) : 0
        GText {
            id: plainT
            width: parent.width; wrapMode: Text.WordWrap
            horizontalAlignment: w.centered ? Text.AlignHCenter : Text.AlignLeft
            wstyle: w.tstyle; font.bold: true; font.pixelSize: w.fs * 0.8; lineHeight: 1.15
            textFormat: Text.PlainText
            opacity: w.noGlass ? 0.85 : 0.75
            text: w.plainText
            y: -Math.max(0, implicitHeight - plainView.height) * plainView.progress
            Behavior on y { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
        }
    }

    // the title above the text (optional)
    GText {
        visible: !w.kinetic && w.props.show_title === true && w.title !== ""
        anchors { left: parent.left; right: parent.right; top: parent.top }
        elide: Text.ElideRight; wstyle: w.tstyle; opacity: 0.6; font.pixelSize: (w.style.font_size || 16) * 0.8
        horizontalAlignment: w.centered ? Text.AlignHCenter : Text.AlignLeft
        text: w.artist !== "" ? w.title + " – " + w.artist : w.title
    }

    // no lyrics to show: say why
    Column {
        visible: !w.kinetic && w.lines.length === 0 && w.plainText === ""
        anchors.centerIn: parent
        width: parent.width
        spacing: w.s(6)
        GText {
            width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
            wstyle: w.tstyle; font.bold: true; font.pixelSize: (w.style.font_size || 16) * 1.05; opacity: 0.8
            text: w.state === "idle" ? I18n.tr("Nothing is playing") : w.title
        }
        GText {
            visible: w.state !== "idle"
            width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
            wstyle: w.tstyle; opacity: 0.55; font.pixelSize: (w.style.font_size || 16) * 0.85
            text: w.state === "loading" ? I18n.tr("Searching lyrics ...")
                : (w.state === "error" ? I18n.tr("The lyrics service cannot be reached")
                : (w.d.instrumental ? I18n.tr("Instrumental") : I18n.tr("No lyrics found for this song")))
        }
    }
}
