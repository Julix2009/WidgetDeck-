// The compiled word shader (core/wordart.frag) for the "Word art" lyrics: built once with qsb when the first such widget appears, for all of them.
// Without qsb the prebuilt file next to the source is used; without that, too, `ready` stays false and the words are drawn as plain letters.
// NOTE: keep curly braces out of the comment lines above "pragma Singleton" (see Feeds.qml).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool ready: false
    readonly property string src: decodeURIComponent(Qt.resolvedUrl("../../core/wordart.frag").toString().replace("file://", ""))
    readonly property string out: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/widgetdeck/wordart.frag.qsb"
    readonly property url url: "file://" + out
    Process {
        running: Quickshell.env("GLASS_FORCE_FAIL") !== "1"          // the same test hook as GlassBackend.qml
        command: ["sh", "-c",
            "mkdir -p \"$(dirname \"$2\")\"; "
            + "for q in qsb qsb6 qsb-qt6 /usr/lib/qt6/bin/qsb /usr/lib64/qt6/bin/qsb /usr/lib/qt/bin/qsb; do "
            + "  if command -v \"$q\" >/dev/null 2>&1; then \"$q\" --qt6 -o \"$2\" \"$1\" && exit 0; fi; "
            + "done; "
            + "[ -f \"$1.qsb\" ] && cp \"$1.qsb\" \"$2\" && exit 0; "
            + "exit 1",
            "sh", root.src, root.out]
        onExited: (code, status) => root.ready = code === 0
    }
}
