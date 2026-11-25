import QtQuick

// Dark / Light / System style selector.
Rectangle {
    id: root
    property var options: []
    property string current
    signal picked(string value)

    width: 360
    height: 40
    radius: 6
    color: Theme.field
    border.color: Theme.divider

    Row {
        anchors.fill: parent
        anchors.margins: 2
        Repeater {
            model: root.options
            delegate: Rectangle {
                required property string modelData
                width: (root.width - 4) / root.options.length
                height: root.height - 4
                radius: 4
                color: modelData === root.current ? Theme.accentDim : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: modelData
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    color: modelData === root.current ? Theme.accent : Theme.textDim
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(modelData)
                }
            }
        }
    }
}
