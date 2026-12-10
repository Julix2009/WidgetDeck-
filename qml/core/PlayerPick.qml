// Which media player (MPRIS) the music and lyrics widgets show: the one that plays; while nothing plays the one that played last (pausing
// does not jump to another program that happens to be first in the list); else the first one. A widget can also ask for a player by name.
// NOTE: keep curly braces out of the comment lines above "pragma Singleton" (see Feeds.qml).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: pick
    property string last: ""                        // D-Bus name of the player that played last
    readonly property var current: {
        var list = Mpris.players.values, first = null, playing = null, recent = null;
        for (var i = 0; i < list.length; i++) {
            var p = list[i];
            if ((p.identity + " " + p.dbusName).toLowerCase().indexOf("playerctld") >= 0) continue;      // a proxy of the others
            var on = p.playbackState === MprisPlaybackState.Playing;
            if (p.dbusName === last) { recent = p; if (on) playing = p; }                               // two play at once: stay with the one shown
            else if (on && !playing) playing = p;
            if (!first) first = p;
        }
        return playing || recent || first;
    }
    readonly property bool playing: current !== null && current.playbackState === MprisPlaybackState.Playing
    function note() { if (playing) last = current.dbusName; }
    onPlayingChanged: Qt.callLater(note)            // later: "current" reads "last", writing it here would be a binding loop
    onCurrentChanged: Qt.callLater(note)
    // the player a widget shows: `want` = its "Player" option (part of the name, empty = automatic)
    function find(want) {
        want = String(want || "").toLowerCase();
        if (want === "") return current;
        var list = Mpris.players.values;
        for (var i = 0; i < list.length; i++) {
            var id = (list[i].identity + " " + list[i].dbusName).toLowerCase();
            if (id.indexOf("playerctld") < 0 && id.indexOf(want) >= 0) return list[i];
        }
        return null;
    }
}
