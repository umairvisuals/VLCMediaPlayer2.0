import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import VLC

// Custom window title bar: logo, menu, panel toggle, title and window buttons.
Rectangle {
    id: root
    property var window
    property bool inPlayer: false
    property bool panelVisible: true
    property string sectionName: "Videos"
    signal menuRequested(real x, real y)
    signal panelToggled()
    signal sectionClicked()
    signal fullscreenToggled()

    height: Theme.titleBarHeight
    color: Theme.titleBar

    // Drag the window by the empty part of the bar; double click maximizes.
    MouseArea {
        anchors.fill: parent
        onPressed: root.window.startSystemMove()
        onDoubleClicked: root.window.visibility === Window.Maximized
                         ? root.window.showNormal() : root.window.showMaximized()
    }

    component TitleButton: Item {
        id: b
        property string icon
        property bool danger: false
        signal clicked()
        width: 30
        height: parent.height
        Rectangle {
            anchors.centerIn: parent
            width: 26
            height: 22
            radius: 5
            color: area.containsMouse ? (b.danger ? "#a03b26" : Theme.hover) : "transparent"
        }
        Icon { anchors.centerIn: parent; name: b.icon; size: 15; color: Theme.textDim; stroke: 1.5 }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: b.clicked()
        }
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        // VLC traffic cone
        Item {
            width: 18
            height: 20
            anchors.verticalCenter: parent.verticalCenter
            Shape {
                anchors.fill: parent
                ShapePath {
                    fillColor: Theme.accent
                    strokeColor: "transparent"
                    startX: 9; startY: 1
                    PathLine { x: 17; y: 17 }
                    PathLine { x: 1; y: 17 }
                    PathLine { x: 9; y: 1 }
                }
                ShapePath {
                    fillColor: "#e8e8e8"
                    strokeColor: "transparent"
                    startX: 6.2; startY: 8
                    PathLine { x: 11.8; y: 8 }
                    PathLine { x: 12.7; y: 10.2 }
                    PathLine { x: 5.3; y: 10.2 }
                    PathLine { x: 6.2; y: 8 }
                }
                ShapePath {
                    fillColor: "#e8e8e8"
                    strokeColor: "transparent"
                    startX: 4.4; startY: 12.4
                    PathLine { x: 13.6; y: 12.4 }
                    PathLine { x: 14.5; y: 14.6 }
                    PathLine { x: 3.5; y: 14.6 }
                    PathLine { x: 4.4; y: 12.4 }
                }
            }
        }
        TitleButton { icon: "more"; onClicked: {
            const p = mapToItem(null, 0, height)
            root.menuRequested(p.x, p.y)
        } }
        TitleButton {
            visible: root.inPlayer
            icon: "panel"
            onClicked: root.panelToggled()
        }
        Rectangle {
            visible: root.inPlayer
            width: 1
            height: 16
            color: Theme.divider
            anchors.verticalCenter: parent.verticalCenter
        }
        Item {
            visible: root.inPlayer
            width: sectionRow.width
            height: parent.height
            anchors.verticalCenter: parent.verticalCenter
            Row {
                id: sectionRow
                spacing: 6
                anchors.verticalCenter: parent.verticalCenter
                Icon { name: "folder"; size: 16; color: Theme.textDim; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: root.sectionName
                    color: Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sectionClicked() }
        }
    }

    Text {
        anchors.centerIn: parent
        text: "VLCMediaPlayer2.0"
        color: Theme.textDim
        font.family: Theme.font
        font.pixelSize: 12
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 8
        height: parent.height
        spacing: 2
        TitleButton { icon: "minimize"; onClicked: root.window.showMinimized() }
        TitleButton {
            icon: root.window.visibility === Window.Maximized ? "restore" : "maximize"
            onClicked: root.window.visibility === Window.Maximized
                       ? root.window.showNormal() : root.window.showMaximized()
        }
        TitleButton { icon: "fullscreen"; onClicked: root.fullscreenToggled() }
        TitleButton { icon: "close"; danger: true; onClicked: root.window.close() }
    }
}
