import QtQuick
import VLC

// Playback screen: the folder as a queue on the left, video on the right.
Item {
    id: root
    property var library
    property string currentPath: ""
    property bool panelVisible: true
    property alias player: vlc
    signal fileActivated(string path)
    signal contextRequested(real x, real y)
    signal fullscreenToggled()

    Rectangle {
        id: panel
        width: root.panelVisible ? 285 : 0
        height: parent.height
        color: Theme.panel
        clip: true
        visible: width > 0
        Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

        Item {
            width: 285
            height: parent.height

            Item {
                id: head
                height: 44
                width: parent.width
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    Item {
                        width: 20; height: 20
                        Icon { anchors.centerIn: parent; name: "back"; size: 18; color: root.library.canGoBack ? Theme.text : Theme.textFaint }
                        MouseArea { anchors.fill: parent; enabled: root.library.canGoBack; onClicked: root.library.goBack() }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.library.breadcrumbs.length ? root.library.breadcrumbs[root.library.breadcrumbs.length - 1] : ""
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                    }
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.library.count + (root.library.count === 1 ? " item" : " items")
                    color: Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: 12
                }
            }
            Rectangle { anchors.top: head.bottom; x: 14; width: parent.width - 28; height: 1; color: Theme.divider }

            ListView {
                anchors.top: head.bottom
                anchors.topMargin: 8
                anchors.bottom: parent.bottom
                width: parent.width
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.library
                delegate: Rectangle {
                    id: row
                    required property string name
                    required property string path
                    required property bool isDir
                    readonly property bool playingNow: path === root.currentPath
                    width: ListView.view.width - 16
                    x: 8
                    height: 36
                    radius: 6
                    color: playingNow ? Theme.accentDim : (area.containsMouse ? Theme.hover : "transparent")
                    Icon {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        name: row.isDir ? "folder" : (row.playingNow ? "play" : "video")
                        size: 16
                        color: row.playingNow ? Theme.accent : Theme.textDim
                    }
                    Text {
                        x: 38
                        width: parent.width - 48
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.name
                        elide: Text.ElideRight
                        color: row.playingNow ? Theme.accent : Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: row.isDir ? root.library.openFolder(row.path) : root.fileActivated(row.path)
                    }
                }
            }
        }
    }

    Rectangle {
        id: videoArea
        anchors.left: panel.right
        anchors.right: parent.right
        height: parent.height
        color: Theme.videoBg
        clip: true

        VlcPlayer {
            id: vlc
            anchors.fill: parent
            volume: AppSettings.volume
        }

        Column {
            anchors.centerIn: parent
            spacing: 12
            visible: !vlc.active
            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "video"; size: 56; color: Theme.textFaint; stroke: 1.2 }
            Text {
                text: "Pick a file to start playing"
                color: Theme.textFaint
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    const p = mapToItem(null, mouse.x, mouse.y)
                    root.contextRequested(p.x, p.y)
                } else if (vlc.active) {
                    vlc.togglePause()
                }
            }
            onDoubleClicked: (mouse) => { if (mouse.button === Qt.LeftButton) root.fullscreenToggled() }
        }
    }
}
