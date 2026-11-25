import QtQuick
import QtQuick.Shapes

// Wedge-shaped volume slider.
Item {
    id: root
    property int value: 80          // 0..100
    property bool muted: false
    signal changed(int value)

    width: 72
    height: 18
    readonly property real v: muted ? 0 : value / 100

    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 4
        ShapePath {
            fillColor: Theme.panel
            strokeColor: "transparent"
            startX: 0; startY: root.height
            PathLine { x: root.width; y: root.height }
            PathLine { x: root.width; y: 0 }
            PathLine { x: 0; y: root.height }
        }
        ShapePath {
            fillColor: Theme.accent
            strokeColor: "transparent"
            startX: 0; startY: root.height
            PathLine { x: root.width * root.v; y: root.height }
            PathLine { x: root.width * root.v; y: root.height * (1 - root.v) }
            PathLine { x: 0; y: root.height }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function pick(mouse) {
            root.changed(Math.round(Math.max(0, Math.min(1, mouse.x / width)) * 100))
        }
        onPressed: (mouse) => pick(mouse)
        onPositionChanged: (mouse) => { if (pressed) pick(mouse) }
    }
}
