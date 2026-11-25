pragma Singleton
import QtQuick
import VLC

// Colors, sizes and fonts taken from the Figma redesign.
QtObject {
    readonly property var accents: ["#d37918", "#a03b26", "#8c721b", "#147428",
                                    "#147a97", "#144497", "#6631b5", "#ab3c80", "#7e7e7e"]
    readonly property color accent: accents[AppSettings.accentIndex]
    // Accent at low strength, used for selected rows and filled sliders.
    readonly property color accentDim: Qt.rgba(accent.r * 0.28, accent.g * 0.28, accent.b * 0.28, 1)

    readonly property bool light: AppSettings.themeMode === "Light"
    readonly property color bg:        light ? "#f2f2f2" : "#0e0e0e"
    readonly property color surface:   light ? "#e6e6e6" : "#191919"
    readonly property color titleBar:  light ? "#dcdcdc" : "#1b1b1b"
    readonly property color panel:     light ? "#ebebeb" : "#0f0f0f"
    readonly property color field:     light ? "#ffffff" : "#151515"
    readonly property color hover:     light ? "#d4d4d4" : "#242424"
    readonly property color selected:  light ? "#cfcfcf" : "#222222"
    readonly property color divider:   light ? "#cccccc" : "#262626"
    readonly property color videoBg:   "#2d2b29"
    readonly property color text:      light ? "#1a1a1a" : "#d6d6d6"
    readonly property color textDim:   light ? "#555555" : "#8c8c8c"
    readonly property color textFaint: light ? "#888888" : "#5e5e5e"

    readonly property string font: "Inter"
    readonly property int fontSize: 13
    readonly property int radius: 6
    readonly property int titleBarHeight: 30
    readonly property int controlBarHeight: 44
    readonly property int sidebarWidth: 160
    readonly property int railWidth: 38

    function pad(n) { return n < 10 ? "0" + n : "" + n }
    function formatTime(ms) {
        var s = Math.max(0, Math.floor(ms / 1000))
        var h = Math.floor(s / 3600)
        var m = Math.floor((s % 3600) / 60)
        return pad(h) + ":" + pad(m) + ":" + pad(s % 60)
    }
}
