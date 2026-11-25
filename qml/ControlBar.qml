import QtQuick
import VLC

// Bottom bar: previous, play, next, time, seek bar, volume and the right-hand tools.
Rectangle {
    id: root
    property var player
    signal previousRequested()
    signal nextRequested()
    signal audioMenuRequested(real x, real y)
    signal subtitleMenuRequested(real x, real y)
    signal settingsRequested()
    signal panelToggled()

    height: Theme.controlBarHeight
    color: Theme.titleBar

    component BarButton: Item {
        id: btn
        property string icon
        property bool active: false
        signal clicked(real mx, real my)
        width: 30
        height: 30
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        Rectangle {
            anchors.fill: parent
            radius: 6
            color: area.containsMouse ? Theme.hover : "transparent"
        }
        Icon {
            anchors.centerIn: parent
            name: btn.icon
            size: 18
            color: btn.active ? Theme.accent : Theme.textDim
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const p = btn.mapToItem(null, 0, 0)
                btn.clicked(p.x, p.y)
            }
        }
    }

    Row {
        id: left
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        BarButton { icon: "prev"; onClicked: root.previousRequested() }
        Rectangle {
            width: 54
            height: 28
            radius: 6
            color: Theme.accent
            anchors.verticalCenter: parent.verticalCenter
            Icon {
                anchors.centerIn: parent
                name: root.player && root.player.playing ? "pause" : "play"
                size: 16
                color: "#0f0f0f"
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.player.togglePause()
            }
        }
        BarButton { icon: "next"; onClicked: root.nextRequested() }
    }

    Text {
        id: timeNow
        anchors.left: left.right
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: Theme.formatTime(root.player ? root.player.time : 0)
        color: Theme.textDim
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    Row {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        BarButton {
            icon: root.player && (root.player.muted || root.player.volume === 0) ? "mute" : "volume"
            onClicked: root.player.muted = !root.player.muted
        }
        VolumeBar {
            anchors.verticalCenter: parent.verticalCenter
            value: root.player ? root.player.volume : 0
            muted: root.player ? root.player.muted : false
            onChanged: (v) => { root.player.muted = false; root.player.volume = v; AppSettings.volume = v }
        }
        Item { width: 14; height: 1 }
        BarButton { icon: "audio"; onClicked: (x, y) => root.audioMenuRequested(x, y) }
        BarButton { icon: "subtitles"; onClicked: (x, y) => root.subtitleMenuRequested(x, y) }
        BarButton { icon: "settings"; onClicked: root.settingsRequested() }
        BarButton { icon: "list"; onClicked: root.panelToggled() }
    }

    Text {
        id: timeTotal
        anchors.right: right.left
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        text: Theme.formatTime(root.player ? root.player.length : 0)
        color: Theme.textDim
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    SeekBar {
        anchors.left: timeNow.right
        anchors.leftMargin: 14
        anchors.right: timeTotal.left
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        value: root.player ? root.player.position : 0
        enabled: root.player ? root.player.active : false
        onSeekRequested: (v) => root.player.seek(v)
    }
}
