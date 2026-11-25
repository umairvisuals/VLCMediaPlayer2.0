import QtQuick
import VLC

// Folder browser: breadcrumb header and a grid of media cards.
Item {
    id: root
    property var library
    property bool gridMode: true
    property alias searchFocused: search.activeFocus
    signal fileActivated(string path)

    // ---- header ----
    Item {
        id: header
        height: 56
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 16
        anchors.rightMargin: 16

        Row {
            id: nav
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14
            Item {
                width: 22; height: 22
                Icon { anchors.centerIn: parent; name: "back"; size: 20; color: root.library.canGoBack ? Theme.text : Theme.textFaint }
                MouseArea { anchors.fill: parent; enabled: root.library.canGoBack; cursorShape: Qt.PointingHandCursor; onClicked: root.library.goBack() }
            }
            Item {
                width: 22; height: 22
                Icon { anchors.centerIn: parent; name: "forward"; size: 20; color: root.library.canGoForward ? Theme.text : Theme.textFaint }
                MouseArea { anchors.fill: parent; enabled: root.library.canGoForward; cursorShape: Qt.PointingHandCursor; onClicked: root.library.goForward() }
            }
        }

        Row {
            id: crumbs
            anchors.left: nav.right
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Repeater {
                model: root.library.breadcrumbs
                delegate: Row {
                    required property string modelData
                    required property int index
                    spacing: 6
                    Text {
                        text: modelData
                        color: index === root.library.breadcrumbs.length - 1 ? Theme.text : Theme.textDim
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        font.weight: index === root.library.breadcrumbs.length - 1 ? Font.DemiBold : Font.Normal
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.library.goToCrumb(index) }
                    }
                    Text {
                        visible: index < root.library.breadcrumbs.length - 1
                        text: "\u25B8"
                        color: Theme.textFaint
                        font.pixelSize: 10
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.library.count + (root.library.count === 1 ? " item" : " items")
                color: Theme.textDim
                font.family: Theme.font
                font.pixelSize: 12
            }
            Item {
                width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter
                Icon { anchors.centerIn: parent; name: "sort"; size: 20; color: Theme.textDim }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: root.library.sortAscending = !root.library.sortAscending }
            }
            Item {
                width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter
                Icon { anchors.centerIn: parent; name: root.gridMode ? "grid" : "list"; size: 20; color: Theme.textDim }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: root.gridMode = !root.gridMode }
            }
            Rectangle {
                width: 250; height: 32; radius: 6
                color: Theme.field
                anchors.verticalCenter: parent.verticalCenter
                Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 16; color: Theme.textDim }
                TextInput {
                    id: search
                    anchors.fill: parent
                    anchors.leftMargin: 34
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    clip: true
                    selectByMouse: true
                    onTextChanged: root.library.filter = text
                    Text {
                        visible: !search.text && !search.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Search"
                        color: Theme.textFaint
                        font: search.font
                    }
                }
            }
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "more"; size: 20; color: Theme.textDim }
        }
    }

    Rectangle {
        id: rule
        anchors.top: header.bottom
        anchors.left: header.left
        anchors.right: header.right
        height: 1
        color: Theme.divider
    }

    // ---- items ----
    GridView {
        id: grid
        anchors.top: rule.bottom
        anchors.topMargin: 12
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 16
        anchors.rightMargin: 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.library

        readonly property int columns: root.gridMode ? Math.max(1, Math.floor(width / 240)) : 1
        cellWidth: Math.floor((width - 8) / columns)
        cellHeight: root.gridMode ? Math.round((cellWidth - 14) * 9 / 16) + 62 : 44

        delegate: Item {
            id: card
            required property string name
            required property string path
            required property bool isDir
            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                id: thumb
                visible: root.gridMode
                x: 0; y: 0
                width: parent.width - 14
                height: Math.round(width * 9 / 16)
                radius: 8
                color: card.isDir ? Theme.surface : "#000000"
                border.color: hit.containsMouse ? Theme.accent : "transparent"
                border.width: 1.5
                Icon {
                    anchors.centerIn: parent
                    name: card.isDir ? "folder" : (/\.(mp3|flac|wav|ogg|opus|m4a|aac|wma|aiff)$/i.test(card.path) ? "music" : "play")
                    size: 34
                    color: card.isDir ? Theme.textDim : Theme.textFaint
                }
            }
            Text {
                visible: root.gridMode
                x: 0
                y: thumb.height + 12
                width: thumb.width
                text: card.name
                elide: Text.ElideRight
                color: Theme.textDim
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }

            // list mode row
            Rectangle {
                visible: !root.gridMode
                anchors.fill: parent
                anchors.rightMargin: 8
                radius: 6
                color: hit.containsMouse ? Theme.hover : "transparent"
                Icon {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    name: card.isDir ? "folder" : "video"
                    size: 18
                    color: Theme.textDim
                }
                Text {
                    x: 44
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 60
                    text: card.name
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                }
            }

            MouseArea {
                id: hit
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.isDir ? root.library.openFolder(card.path) : root.fileActivated(card.path)
            }
        }

        Text {
            anchors.centerIn: parent
            visible: grid.count === 0
            text: root.library.filter ? "No results" : "This folder has no media files"
            color: Theme.textFaint
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
        }
    }
}
