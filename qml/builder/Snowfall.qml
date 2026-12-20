import QtQuick
import QtQuick.Window

Item {
    id: snow

    required property color flakeColor
    property bool subtle: false
    property real time: 0

    Timer {
        interval: 50
        repeat: true
        running: snow.visible && snow.Window.visibility !== Window.Hidden && snow.Window.visibility !== Window.Minimized
        onTriggered: snow.time += interval / 1000
    }

    Repeater {
        model: snow.subtle ? 16 : 56
        delegate: Rectangle {
            readonly property real column: Math.random()
            readonly property real offset: Math.random()
            readonly property real size: Math.random()
            readonly property real speed: snow.subtle ? 12 + size * 12 : 38 + size * 44
            readonly property real travel: snow.height + width

            width: snow.subtle ? 2 + size * 1.5 : 3 + size * 5
            height: width
            radius: width / 2
            antialiasing: true
            color: snow.flakeColor
            opacity: snow.subtle ? 0.10 + size * 0.12 : 0.35 + size * 0.50
            x: column * (snow.width - width) + 7 * Math.sin(snow.time * 0.8 + offset * 2 * Math.PI)
            y: (offset * travel + snow.time * speed) % travel - height
        }
    }
}
