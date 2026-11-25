import QtQuick
import VLC

// Left navigation. Full width with labels in the library, icon-only rail in the player.
Rectangle {
    id: root
    property bool compact: false
    property string current: "Videos"
    signal sectionPicked(string name)
    signal addItemRequested()

    width: compact ? Theme.railWidth : Theme.sidebarWidth
    color: Theme.surface
    radius: compact ? 0 : 8

    readonly property var items: [
        { name: "Home", icon: "home" },
        { name: "Videos", icon: "video" },
        { name: "Music", icon: "music" },
        { name: "Network", icon: "network" },
        { name: "Playlists", icon: "playlist" },
        { name: "Recent", icon: "recent" },
        { name: "Add item", icon: "add" }
    ]

    Column {
        anchors.top: parent.top
        anchors.topMargin: 10
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.compact ? 0 : 8
        anchors.rightMargin: root.compact ? 0 : 8
        spacing: root.compact ? 6 : 2

        Repeater {
            model: root.items
            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool isCurrent: !root.compact && modelData.name === root.current
                width: parent.width
                height: root.compact ? 34 : 35
                radius: 6
                color: isCurrent ? Theme.selected : (area.containsMouse ? Theme.hover : "transparent")

                Icon {
                    x: root.compact ? (parent.width - width) / 2 : 12
                    anchors.verticalCenter: parent.verticalCenter
                    name: row.modelData.icon
                    size: 18
                    color: root.compact && row.modelData.name === root.current ? Theme.accent : Theme.textDim
                }
                Text {
                    visible: !root.compact
                    x: 44
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.name
                    color: row.isCurrent ? Theme.text : Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: row.modelData.name === "Add item"
                               ? root.addItemRequested()
                               : root.sectionPicked(row.modelData.name)
                }
            }
        }
    }
}
