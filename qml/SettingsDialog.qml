import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import VLC

// "Global Settings" dialog. General is fully wired; other pages are placeholders.
Popup {
    id: root
    property string page: "General"

    parent: Overlay.overlay
    modal: true
    focus: true
    padding: 0
    anchors.centerIn: parent
    width: Math.min(900, Overlay.overlay ? Overlay.overlay.width - 60 : 900)
    height: Math.min(740, Overlay.overlay ? Overlay.overlay.height - 60 : 740)
    closePolicy: Popup.CloseOnEscape

    Overlay.modal: Rectangle { color: "#99000000" }
    background: Rectangle {
        radius: 14
        color: Theme.panel
        border.color: Theme.divider
    }

    readonly property var groups: [
        { title: "App", items: [
            { name: "General", icon: "settings" }, { name: "Interface", icon: "panel" },
            { name: "Privacy", icon: "info" }, { name: "Controls", icon: "list" } ] },
        { title: "Media", items: [
            { name: "Playback", icon: "play" }, { name: "Video", icon: "video" },
            { name: "Audio", icon: "audio" }, { name: "Subtitles", icon: "subtitles" },
            { name: "Library", icon: "folder" } ] },
        { title: "System", items: [
            { name: "Network", icon: "network" }, { name: "Performance", icon: "settings" },
            { name: "Recording", icon: "record" }, { name: "Extensions", icon: "add" } ] }
    ]

    FileDialog {
        id: logPicker
        title: "Log file"
        fileMode: FileDialog.SaveFile
        onAccepted: AppSettings.logFile = selectedFile.toString().replace("file://", "")
    }

    // ---- left column ----
    Rectangle {
        id: side
        x: 10
        y: 10
        width: 250
        height: parent.height - 20
        radius: 10
        color: Theme.surface

        Rectangle {
            id: searchBox
            x: 0; y: 0
            width: parent.width
            height: 40
            radius: 10
            color: Theme.field
            Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 16; color: Theme.textDim }
            TextInput {
                id: navSearch
                anchors.fill: parent
                anchors.leftMargin: 40
                anchors.rightMargin: 10
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                clip: true
                Text {
                    visible: !navSearch.text
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Search"
                    color: Theme.textFaint
                    font: navSearch.font
                }
            }
        }

        Flickable {
            anchors.top: searchBox.bottom
            anchors.topMargin: 8
            anchors.bottom: parent.bottom
            width: parent.width
            contentHeight: navCol.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: navCol
                width: parent.width
                Repeater {
                    model: root.groups
                    delegate: Column {
                        required property var modelData
                        width: navCol.width
                        Text {
                            x: 14
                            height: 32
                            verticalAlignment: Text.AlignVCenter
                            text: modelData.title
                            color: Theme.textFaint
                            font.family: Theme.font
                            font.pixelSize: 12
                        }
                        Repeater {
                            model: modelData.items.filter(i => !navSearch.text
                                    || i.name.toLowerCase().indexOf(navSearch.text.toLowerCase()) >= 0)
                            delegate: Rectangle {
                                id: navRow
                                required property var modelData
                                readonly property bool isCurrent: modelData.name === root.page
                                x: 6
                                width: navCol.width - 12
                                height: 40
                                radius: 6
                                color: isCurrent ? Theme.selected : (navArea.containsMouse ? Theme.hover : "transparent")
                                Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: modelData.icon; size: 18
                                       color: navRow.isCurrent ? Theme.accent : Theme.textDim }
                                Text {
                                    x: 42
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.name
                                    color: navRow.isCurrent ? Theme.text : Theme.textDim
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                }
                                MouseArea { id: navArea; anchors.fill: parent; hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor; onClicked: root.page = modelData.name }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- right side ----
    Item {
        anchors.left: side.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        Rectangle {
            id: head
            width: parent.width
            height: 56
            color: Theme.bg
            radius: 14
            // square off the left and bottom edges, only the top right corner is round
            Rectangle { width: 20; height: parent.height; color: parent.color }
            Rectangle { width: parent.width; height: 14; anchors.bottom: parent.bottom; color: parent.color }
            Text {
                x: 24
                anchors.verticalCenter: parent.verticalCenter
                text: root.page + " Settings"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 15
            }
            Item {
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                width: 28; height: 28
                Icon { anchors.centerIn: parent; name: "close"; size: 18; color: Theme.textDim }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.close() }
            }
        }

        Flickable {
            anchors.top: head.bottom
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            contentHeight: general.height + 40
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            component SectionTitle: Text {
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 17
                height: 52
                verticalAlignment: Text.AlignVCenter
            }
            component SettingRow: Item {
                id: sr
                property string label
                default property alias content: holder.data
                width: general.width
                height: 46
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: sr.label
                    color: Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                }
                Item {
                    id: holder
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: childrenRect.width
                    height: childrenRect.height
                }
            }
            component Choice: Rectangle {
                id: ch
                property var options: []
                property string current
                signal picked(string value)
                width: 360
                height: 40
                radius: 6
                color: Theme.field
                border.color: Theme.divider
                Text {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: ch.current
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                }
                Icon { anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                       name: "chevron-down"; size: 16; color: Theme.textDim }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const i = (ch.options.indexOf(ch.current) + 1) % ch.options.length
                        ch.picked(ch.options[i])
                    }
                }
            }

            Column {
                id: general
                visible: root.page === "General"
                x: 24
                width: parent.width - 48

                SectionTitle { text: "Appearance" }
                SettingRow { label: "Interface language"; Choice { options: ["English"]; current: "English" } }
                SettingRow {
                    label: "Theme"
                    SegmentedControl {
                        options: ["Dark", "Light", "System"]
                        current: AppSettings.themeMode
                        onPicked: (v) => AppSettings.themeMode = v
                    }
                }
                SettingRow {
                    label: "Accent color"
                    Rectangle {
                        width: swatches.width + 12
                        height: 44
                        radius: 6
                        color: Theme.field
                        Row {
                            id: swatches
                            anchors.centerIn: parent
                            spacing: 6
                            Repeater {
                                model: Theme.accents
                                delegate: Rectangle {
                                    required property string modelData
                                    required property int index
                                    width: 32; height: 32; radius: 5
                                    color: "transparent"
                                    border.color: AppSettings.accentIndex === index ? modelData : "transparent"
                                    border.width: 1.5
                                    Rectangle { anchors.centerIn: parent; width: 22; height: 22; radius: 3; color: modelData }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: AppSettings.accentIndex = index }
                                }
                            }
                        }
                    }
                }

                SectionTitle { text: "Startup" }
                SettingRow { label: "Show confirmation and error dialogs"
                    ToggleSwitch { checked: AppSettings.confirmDialogs; onToggled: (v) => AppSettings.confirmDialogs = v } }
                SettingRow { label: "Check for updates automatically"
                    ToggleSwitch { checked: AppSettings.checkUpdates; onToggled: (v) => AppSettings.checkUpdates = v } }

                SectionTitle { text: "Diagnostics" }
                SettingRow { label: "Developer mode"
                    ToggleSwitch { checked: AppSettings.developerMode; onToggled: (v) => AppSettings.developerMode = v } }
                SettingRow { label: "Save a log"
                    ToggleSwitch { checked: AppSettings.saveLog; onToggled: (v) => AppSettings.saveLog = v } }
                SettingRow {
                    label: "Log file"
                    Row {
                        spacing: 16
                        Rectangle {
                            width: 230; height: 36; radius: 6; color: Theme.bg
                            Text {
                                anchors.fill: parent; anchors.margins: 10
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideMiddle
                                text: AppSettings.logFile
                                color: Theme.textDim
                                font.family: Theme.font; font.pixelSize: 12
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 114
                            horizontalAlignment: Text.AlignHCenter
                            text: "Browse"
                            color: Theme.textDim
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize
                            font.weight: Font.DemiBold
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: logPicker.open() }
                        }
                    }
                }
                SettingRow {
                    label: "Log details"
                    Choice {
                        options: ["Errors only", "Warnings", "Debug"]
                        current: AppSettings.logDetails
                        onPicked: (v) => AppSettings.logDetails = v
                    }
                }
            }

            Text {
                visible: root.page !== "General"
                x: 24
                y: 24
                text: root.page + " options are not built yet."
                color: Theme.textFaint
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
