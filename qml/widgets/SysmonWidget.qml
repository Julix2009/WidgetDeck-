import QtQuick
import Quickshell.Io
import "../core"

Item {
    id: w
    property var style: ({})
    property var props: ({})
    property real innerRadius: 8
    property real cpu: 0
    property real ram: 0
    property real ramUsedGb: 0
    property real ramTotalGb: 0
    property var prev: null
    property bool covered: false           // a fullscreen window is in front (WidgetHost)
    readonly property bool live: Window.window !== null && Window.window.visible && !covered
    readonly property real seconds: Math.max(0.25, Number(props.poll_s) || 1)      // never "sleep NaN": the loop would spin

    readonly property var items: {
        var a = [];
        if (props.show_cpu) a.push({ name: "CPU", v: cpu, text: Math.round(cpu * 100) + "%" });
        if (props.show_ram) a.push({ name: "RAM", v: ram, text: ramUsedGb.toFixed(1) + " / " + Math.round(ramTotalGb) + " GB" });
        return a;
    }

    // one long-lived shell prints a sample per interval (cheaper than spawning a process every time)
    Feed {
        id: poll
        key: "sysmon:" + w.seconds
        command: ["sh", "-c", "while :; do read -r l < /proc/stat; echo \"$l\"; while read -r k v _; do case $k in MemTotal:|MemAvailable:) echo \"$k $v\" ;; esac; done < /proc/meminfo; echo; sleep " + w.seconds + "; done"]
        interval: 0
        active: w.live
        property real total: 0
        property real avail: 0
        onGot: line => {
                if (line.indexOf("cpu ") === 0) {
                    var v = line.trim().split(/\s+/).slice(1, 9).map(Number);      // without guest time: "user" already contains it
                    var idle = v[3] + v[4], tot = v.reduce(function (a, b) { return a + b; }, 0);
                    if (w.prev && tot > w.prev[1]) w.cpu = Math.max(0, Math.min(1, 1 - (idle - w.prev[0]) / (tot - w.prev[1])));
                    w.prev = [idle, tot];
                } else if (line.indexOf("MemTotal") === 0) total = parseInt(line.split(/\s+/)[1]);
                else if (line.indexOf("MemAvailable") === 0) {
                    avail = parseInt(line.split(/\s+/)[1]);
                    if (total > 0) { w.ram = (total - avail) / total; w.ramUsedGb = (total - avail) / 1048576; w.ramTotalGb = total / 1048576; }
                }
            }
    }

    // rings
    Row {
        visible: (w.props ? w.props.design : "") === "rings"
        anchors.fill: parent
        Repeater {
            model: (w.props ? w.props.design : "") === "rings" ? w.items.length : 0
            delegate: Item {
                id: metric
                required property int index
                readonly property var reading: w.items[index] || ({ name: "", v: 0 })
                width: w.width / Math.max(1, w.items.length); height: w.height
                Ring {
                    anchors.centerIn: parent
                    width: Math.min(parent.width * 0.92, parent.height * 0.98); height: width
                    // Recreating the ring used to snap it to the latest sample.
                    value: metric.reading.v
                    barColor: w.style.accent
                    trackColor: Qt.rgba(1, 1, 1, 0.13)
                    Column {
                        anchors.centerIn: parent
                        spacing: -2
                        GText { anchors.horizontalCenter: parent.horizontalCenter; wstyle: w.style; font.bold: true; font.pixelSize: w.style.font_size * 1.7; text: Math.round(metric.reading.v * 100) + "%" }
                        GText { anchors.horizontalCenter: parent.horizontalCenter; wstyle: w.style; opacity: 0.6; font.pixelSize: w.style.font_size * 0.85; text: metric.reading.name }
                    }
                }
            }
        }
    }
    // bars
    Column {
        visible: (w.props ? w.props.design : "") === "bars"
        anchors.fill: parent
        spacing: 0
        Repeater {
            model: (w.props ? w.props.design : "") === "bars" ? w.items : []
            delegate: Item {
                required property var modelData
                width: w.width; height: w.height / Math.max(1, w.items.length)
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width; height: Math.max(16, w.style.font_size) * 2.6
                    GText { wstyle: w.style; font.bold: true; text: modelData.name }
                    GText { anchors.right: parent.right; wstyle: w.style; opacity: 0.65; font.pixelSize: w.style.font_size * 0.9; text: modelData.text }
                    Rectangle { y: parent.height - height; width: parent.width; height: Math.max(16, w.style.font_size) * 0.55; radius: height / 2; color: Qt.rgba(1, 1, 1, 0.13)
                        Rectangle { width: Math.max(parent.height, parent.width * modelData.v); height: parent.height; radius: height / 2; color: w.style.accent
                            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } } }
                    }
                }
            }
        }
    }
}
