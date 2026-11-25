import QtQuick
import QtQuick.Shapes

// Line icons drawn from SVG path data so they can take any color.
Item {
    id: root
    property string name
    property color color: "#d6d6d6"
    property int size: 20
    property real stroke: 1.6

    width: size
    height: size

    readonly property var filledNames: ["play", "pause", "stop", "more"]
    readonly property var paths: ({
        "home": "M4 11 L12 4 L20 11 M6 10 V20 H18 V10",
        "video": "M4 5 H20 V19 H4 Z M10 9 L15 12 L10 15 Z",
        "music": "M9 18 V6 L19 4 V16 M9.5 18 A2.5 2.5 0 1 0 4.5 18 A2.5 2.5 0 1 0 9.5 18 M19.5 16 A2.5 2.5 0 1 0 14.5 16 A2.5 2.5 0 1 0 19.5 16",
        "network": "M12.8 12 A0.8 0.8 0 1 0 11.2 12 A0.8 0.8 0 1 0 12.8 12 M8.5 8.5 A5 5 0 0 0 8.5 15.5 M15.5 8.5 A5 5 0 0 1 15.5 15.5 M5.5 6 A9 9 0 0 0 5.5 18 M18.5 6 A9 9 0 0 1 18.5 18",
        "playlist": "M4 7 H16 M4 12 H12 M4 17 H12 M15 13 L21 16.5 L15 20 Z",
        "recent": "M4 12 A8 8 0 1 0 6 6.5 M4 4 V8 H8 M12 8 V12 L15 14",
        "add": "M12 5 V19 M5 12 H19",
        "back": "M19 12 H5 M11 6 L5 12 L11 18",
        "forward": "M5 12 H19 M13 6 L19 12 L13 18",
        "sort": "M8 19 V5 M4 9 L8 5 L12 9 M16 5 V19 M12 15 L16 19 L20 15",
        "grid": "M4 4 H10 V10 H4 Z M14 4 H20 V10 H14 Z M4 14 H10 V20 H4 Z M14 14 H20 V20 H14 Z",
        "search": "M17 10.5 A6.5 6.5 0 1 0 4 10.5 A6.5 6.5 0 1 0 17 10.5 M15.5 15.5 L20 20",
        "more": "M4 11 H6 V13 H4 Z M11 11 H13 V13 H11 Z M18 11 H20 V13 H18 Z",
        "play": "M7 4 L19 12 L7 20 Z",
        "pause": "M7 5 H10 V19 H7 Z M14 5 H17 V19 H14 Z",
        "prev": "M7 5 V19 M18 5 L9 12 L18 19 Z",
        "next": "M17 5 V19 M6 5 L15 12 L6 19 Z",
        "stop": "M6 6 H18 V18 H6 Z",
        "record": "M21 12 A9 9 0 1 0 3 12 A9 9 0 1 0 21 12 M15 12 A3 3 0 1 0 9 12 A3 3 0 1 0 15 12",
        "volume": "M4 9 H8 L13 5 V19 L8 15 H4 Z M16 9 A4 4 0 0 1 16 15",
        "mute": "M4 9 H8 L13 5 V19 L8 15 H4 Z M16 9 L21 15 M21 9 L16 15",
        "audio": "M4 10 V14 M8 7 V17 M12 4 V20 M16 7 V17 M20 10 V14",
        "subtitles": "M3 6 H21 V18 H3 Z M6 13 H11 M13 13 H18 M6 16 H9 M12 16 H18",
        "settings": "M15 12 A3 3 0 1 0 9 12 A3 3 0 1 0 15 12 M12 3 V5.5 M12 18.5 V21 M3 12 H5.5 M18.5 12 H21 M5.6 5.6 L7.4 7.4 M16.6 16.6 L18.4 18.4 M5.6 18.4 L7.4 16.6 M16.6 7.4 L18.4 5.6",
        "list": "M4 6 H20 M4 12 H20 M4 18 H20",
        "close": "M5 5 L19 19 M19 5 L5 19",
        "minimize": "M5 12 H19",
        "maximize": "M5 5 H19 V19 H5 Z",
        "restore": "M8 8 V4 H20 V16 H16 M4 8 H16 V20 H4 Z",
        "fullscreen": "M4 9 V4 H9 M15 4 H20 V9 M20 15 V20 H15 M9 20 H4 V15",
        "folder": "M3 6 H9 L11 8 H21 V19 H3 Z",
        "chevron": "M9 5 L16 12 L9 19",
        "chevron-down": "M5 9 L12 16 L19 9",
        "quit": "M10 4 H5 V20 H10 M9 12 H20 M15 7 L20 12 L15 17",
        "hide-ui": "M4 4 H20 V20 H4 Z M8 8 L16 16",
        "panel": "M4 5 H20 V19 H4 Z M10 5 V19",
        "info": "M21 12 A9 9 0 1 0 3 12 A9 9 0 1 0 21 12 M12 11 V17 M12 7.5 V8"
    })

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        layer.enabled: true
        layer.samples: 4

        ShapePath {
            strokeWidth: root.stroke
            strokeColor: root.color
            fillColor: root.filledNames.indexOf(root.name) >= 0 ? root.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.name] || "" }
        }
    }
}
