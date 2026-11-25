import QtQuick
import QtQuick.Controls

// Right-click menu from the design. Entries: { text, shortcut, icon, enabled, action, children }.
Popup {
    id: root
    property var entries: []
    property var subEntries: []
    property real subOffset: 0
    readonly property int rowHeight: 38

    parent: Overlay.overlay
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: 280 + (subEntries.length > 0 ? 250 : 0)
    height: Math.max(mainCol.height, subEntries.length > 0 ? subOffset + subCol.height : 0)
    background: Item {}

    function openAt(px, py, list) {
        entries = list
        subEntries = []
        const win = Overlay.overlay
        x = Math.max(6, Math.min(px, win.width - 290))
        y = Math.max(6, Math.min(py, win.height - mainCol.height - 6))
        open()
    }

    onClosed: subEntries = []

    component Row_: Rectangle {
        id: row
        property var entry
        property bool hasChildren: entry && entry.children !== undefined
        signal hovered()
        signal picked()
        width: parent.width
        height: root.rowHeight
        radius: 6
        opacity: entry && entry.enabled === false ? 0.4 : 1
        color: area.containsMouse ? Theme.hover : "transparent"

        Item {
            x: 12
            width: 22
            height: parent.height
            Icon {
                anchors.centerIn: parent
                visible: row.entry && row.entry.icon !== undefined && row.entry.icon !== ""
                name: row.entry && row.entry.icon ? row.entry.icon : ""
                size: 17
                color: row.entry && row.entry.checked ? Theme.accent : Theme.accent
            }
            Text {
                anchors.centerIn: parent
                visible: row.entry && row.entry.checked === true && !(row.entry.icon)
                text: "\u2022"
                color: Theme.accent
                font.pixelSize: 18
            }
        }
        Text {
            x: 46
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 120
            elide: Text.ElideRight
            text: row.entry ? row.entry.text : ""
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
        }
        Text {
            visible: !row.hasChildren
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: row.entry && row.entry.shortcut ? row.entry.shortcut : ""
            color: Theme.textFaint
            font.family: Theme.font
            font.pixelSize: 12
        }
        Icon {
            visible: row.hasChildren
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            name: "chevron"
            size: 14
            color: Theme.textDim
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: !row.entry || row.entry.enabled !== false
            cursorShape: Qt.PointingHandCursor
            onEntered: row.hovered()
            onClicked: row.picked()
        }
    }

    Rectangle {
        id: mainBox
        width: 280
        height: mainCol.height
        radius: 10
        color: Theme.surface
        border.color: Theme.divider

        Column {
            id: mainCol
            width: parent.width
            padding: 6
            topPadding: 6
            bottomPadding: 6
            Repeater {
                model: root.entries
                delegate: Row_ {
                    required property var modelData
                    required property int index
                    entry: modelData
                    width: mainBox.width - 12
                    x: 6
                    onHovered: {
                        if (hasChildren) {
                            root.subEntries = modelData.children
                            root.subOffset = y + 6
                        } else {
                            root.subEntries = []
                        }
                    }
                    onPicked: {
                        if (hasChildren) return
                        root.close()
                        if (modelData.action) modelData.action()
                    }
                }
            }
        }
    }

    Rectangle {
        visible: root.subEntries.length > 0
        x: 286
        y: root.subOffset
        width: 244
        height: subCol.height
        radius: 10
        color: Theme.surface
        border.color: Theme.divider

        Column {
            id: subCol
            width: parent.width
            padding: 6
            Repeater {
                model: root.subEntries
                delegate: Row_ {
                    required property var modelData
                    entry: modelData
                    width: 232
                    x: 6
                    onPicked: {
                        root.close()
                        if (modelData.action) modelData.action()
                    }
                }
            }
        }
    }
}
