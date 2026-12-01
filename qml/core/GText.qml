// Text that follows the widget style; on liquid glass it gets a fine dark shadow so it stays legible.
import QtQuick

Text {
    property var wstyle: ({})
    // Below the default font size 16 only the letters get smaller: the line box keeps the height it has at 16, so texts keep their distance.
    // Fonts that follow the widget size instead of the font size set `shrink: 1` (or pass a style with lead: false).
    property real shrink: wstyle.lead === false ? 1 : Math.min(1, (wstyle.font_size || 16) / 16)
    topPadding: Math.round(font.pixelSize * 0.605 * (1 / shrink - 1))
    bottomPadding: topPadding
    color: wstyle.fg || "#f2f4f8"
    font.family: Fonts.resolve(wstyle.font)
    font.pixelSize: wstyle.font_size || 16
    renderType: Text.QtRendering
    style: wstyle.mode === "liquid" ? Text.Raised : Text.Normal
    styleColor: "#73000000"
}
