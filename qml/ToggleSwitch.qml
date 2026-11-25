import QtQuick

// ON / OFF switch from the settings dialog.
Rectangle {
    id: root
    property bool checked: false
    signal toggled(bool value)

    width: 74
    height: 32
    radius: 6
    color: Theme.field
    border.color: Theme.divider

    Rectangle {
        // tinted half behind the active label
        width: parent.width / 2 - 4
        height: parent.height - 8
        y: 4
        x: root.checked ? 4 : parent.width / 2
        radius: 4
        color: root.checked ? Theme.accentDim : "transparent"
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? 4 + (parent.width / 2 - 4 - width) / 2 : parent.width / 2 + (parent.width / 2 - 4 - width) / 2
        text: root.checked ? "ON" : "OFF"
        font.family: Theme.font
        font.pixelSize: 12
        color: root.checked ? Theme.accent : Theme.textFaint
    }
    Rectangle {
        // the knob, on the opposite side of the label
        width: parent.width / 2 - 10
        height: parent.height - 8
        y: 4
        radius: 4
        x: root.checked ? parent.width / 2 + 6 : 4
        color: root.checked ? Theme.accent : "#4a4a4a"
        Behavior on x { NumberAnimation { duration: 120 } }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
