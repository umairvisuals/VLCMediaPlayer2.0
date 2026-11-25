import QtQuick

// Progress bar: dark track, dimmed accent fill and an accent handle.
Item {
    id: root
    property real value: 0          // 0..1
    property bool enabled: true
    signal seekRequested(real value)

    height: 24
    property bool dragging: false
    property real dragValue: 0
    readonly property real shown: dragging ? dragValue : value

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 20
        radius: 4
        color: Theme.panel

        Rectangle {
            width: Math.max(0, Math.min(track.width, root.shown * track.width))
            height: parent.height
            radius: 4
            color: Theme.accentDim
        }
        Rectangle {
            x: Math.max(0, Math.min(track.width - width, root.shown * track.width - width / 2))
            width: 6
            height: parent.height
            radius: 3
            color: Theme.accent
            visible: root.enabled
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        function update(mouse) {
            root.dragValue = Math.max(0, Math.min(1, mouse.x / width))
        }
        onPressed: (mouse) => { root.dragging = true; update(mouse) }
        onPositionChanged: (mouse) => { if (root.dragging) update(mouse) }
        onReleased: {
            root.dragging = false
            root.seekRequested(root.dragValue)
        }
    }
}
