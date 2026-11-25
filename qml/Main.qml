import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Window
import VLC

ApplicationWindow {
    id: win

    property string startupFile: ""
    property string section: "Videos"
    property string currentPath: ""
    property bool inPlayer: false
    property bool panelVisible: true
    property bool uiHidden: false
    property bool chromeAwake: true
    property real rate: 1.0
    readonly property bool fullscreen: visibility === Window.FullScreen
    readonly property bool chromeShown: !uiHidden && (!fullscreen || chromeAwake)
    readonly property bool barShown: chromeShown && (inPlayer || player.active)
    readonly property var player: playerView.player
    readonly property bool typing: libraryView.searchFocused

    width: 1280
    height: 720
    minimumWidth: 820
    minimumHeight: 480
    visible: true
    title: "VLC Media Player"
    flags: Qt.Window | Qt.FramelessWindowHint
    color: Theme.bg
    font.family: Theme.font
    background: Rectangle { color: Theme.bg }

    LibraryModel { id: library }

    // ---- helpers ----------------------------------------------------------

    function localPath(url) {
        return url.toString().replace(/^file:\/\/(\/(?=[A-Za-z]:))?/, "")
    }

    function playFile(path) {
        const dir = path.substring(0, path.lastIndexOf("/"))
        if (dir && dir !== library.folder)
            library.openFolder(dir)
        currentPath = path
        inPlayer = true
        player.source = Qt.url("file://" + (path.startsWith("/") ? "" : "/") + path)
    }

    function playUrl(text) {
        const u = text.trim()
        if (!u) return
        currentPath = ""
        inPlayer = true
        player.source = u
    }

    function nextItem() {
        const p = library.nextMedia(currentPath)
        if (p) playFile(p)
    }
    function previousItem() {
        // restart the current item first, like VLC does when it is more than a few seconds in
        if (player.time > 3000) { player.seek(0); return }
        const p = library.previousMedia(currentPath)
        if (p) playFile(p)
    }
    function toggleFullscreen() {
        if (fullscreen) showNormal(); else showFullScreen()
    }
    function setRate(r) {
        rate = Math.max(0.25, Math.min(4, r))
        player.setRate(rate)
    }
    function goSection(name) {
        if (name === "Network") { streamDialog.open(); return }
        section = name
        inPlayer = false
        library.openSection(name === "Playlists" ? "Home" : name)
    }

    function trackEntries(list, setter, offLabel) {
        const out = [{ text: offLabel, checked: false, action: () => setter(-1) }]
        for (const t of list) {
            const parts = t.split("|")
            const id = parseInt(parts[0])
            if (id < 0) continue
            out.push({ text: parts.slice(1).join("|"), action: () => setter(id) })
        }
        return out
    }
    function audioEntries() {
        return trackEntries(player.audioTracks(), (id) => player.setAudioTrack(id), "Disable")
            .concat([{ text: player.muted ? "Unmute" : "Mute", shortcut: "M", action: () => player.muted = !player.muted }])
    }
    function subtitleEntries() {
        return [{ text: "Add Subtitle File...", action: () => subtitlePicker.open() }]
            .concat(trackEntries(player.subtitleTracks(), (id) => player.setSubtitleTrack(id), "Disable"))
    }
    function playbackEntries() {
        return [
            { text: "Jump Forward", shortcut: "Ctrl + Right", action: () => player.skip(10000) },
            { text: "Jump Backward", shortcut: "Ctrl + Left", action: () => player.skip(-10000) },
            { text: "Faster", shortcut: "]", action: () => setRate(rate * 1.25) },
            { text: "Normal Speed", shortcut: "=", action: () => setRate(1) },
            { text: "Slower", shortcut: "[", action: () => setRate(rate / 1.25) }
        ]
    }
    function openMediaEntries() {
        return [
            { text: "Open File...", shortcut: "Ctrl + O", action: () => filePicker.open() },
            { text: "Open Folder...", shortcut: "Ctrl + F", action: () => folderPicker.open() },
            { text: "Open Network Stream...", shortcut: "Ctrl + N", action: () => streamDialog.open() }
        ]
    }
    function contextEntries() {
        return [
            { text: "Play", shortcut: "Space", icon: "play", action: () => player.togglePause() },
            { text: "Stop", shortcut: "S", icon: "stop", action: () => player.stop() },
            { text: "Previous Item", shortcut: "P", icon: "prev", action: () => previousItem() },
            { text: "Next Item", shortcut: "N", icon: "next", action: () => nextItem() },
            { text: "Record", shortcut: "R", icon: "record", enabled: false },
            { text: "Hide UI", shortcut: "Ctrl + \\", icon: "hide-ui", action: () => uiHidden = !uiHidden },
            { text: "Playback", icon: "play", children: playbackEntries() },
            { text: "Video", icon: "video", children: [
                { text: "Fullscreen", shortcut: "F", action: () => toggleFullscreen() } ] },
            { text: "Audio", icon: "audio", children: audioEntries() },
            { text: "Subtitle", icon: "subtitles", children: subtitleEntries() },
            { text: "More Settings", icon: "settings", children: [
                { text: "Preferences", shortcut: "Ctrl + P", action: () => settings.open() } ] },
            { text: "Playlist", icon: "playlist", children: [
                { text: panelVisible ? "Hide Playlist" : "Show Playlist", shortcut: "Ctrl + L",
                  action: () => panelVisible = !panelVisible } ] },
            { text: "Open Media", icon: "folder", children: openMediaEntries() },
            { text: "Quit VLC", shortcut: "Ctrl + Q", icon: "quit", action: () => Qt.quit() }
        ]
    }
    function mainMenuEntries() {
        return [
            { text: "Media", children: openMediaEntries().concat([
                { text: "Quit", shortcut: "Ctrl + Q", action: () => Qt.quit() }]) },
            { text: "Playback", children: [
                { text: "Play", shortcut: "Space", action: () => player.togglePause() },
                { text: "Stop", shortcut: "S", action: () => player.stop() },
                { text: "Previous", shortcut: "P", action: () => previousItem() },
                { text: "Next", shortcut: "N", action: () => nextItem() } ].concat(playbackEntries()) },
            { text: "Audio", children: audioEntries() },
            { text: "Video", children: [{ text: "Fullscreen", shortcut: "F", action: () => toggleFullscreen() }] },
            { text: "Subtitle", children: subtitleEntries() },
            { text: "Tools", children: [{ text: "Preferences", shortcut: "Ctrl + P", action: () => settings.open() }] },
            { text: "View", children: [
                { text: panelVisible ? "Hide Playlist" : "Show Playlist", shortcut: "Ctrl + L",
                  action: () => panelVisible = !panelVisible },
                { text: "Hide UI", shortcut: "Ctrl + \\", action: () => uiHidden = !uiHidden } ] },
            { text: "Help", children: [{ text: "About", action: () => aboutDialog.open() }] }
        ]
    }

    // ---- layout -----------------------------------------------------------

    TitleBar {
        id: titleBar
        window: win
        visible: win.chromeShown
        height: visible ? Theme.titleBarHeight : 0
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        inPlayer: win.inPlayer
        panelVisible: win.panelVisible
        sectionName: win.section
        onMenuRequested: (x, y) => menu.openAt(x, y, win.mainMenuEntries())
        onPanelToggled: win.panelVisible = !win.panelVisible
        onSectionClicked: win.goSection(win.section)
        onFullscreenToggled: win.toggleFullscreen()
    }

    Item {
        id: content
        anchors.top: titleBar.bottom
        anchors.bottom: controlBar.top
        anchors.left: parent.left
        anchors.right: parent.right

        Sidebar {
            id: sidebar
            visible: win.chromeShown
            compact: win.inPlayer
            current: win.section
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: win.inPlayer ? 0 : 8
            anchors.topMargin: win.inPlayer ? 0 : 6
            onSectionPicked: (name) => win.goSection(name)
            onAddItemRequested: filePicker.open()
        }

        LibraryView {
            id: libraryView
            visible: !win.inPlayer
            library: library
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: sidebar.visible ? sidebar.right : parent.left
            anchors.right: parent.right
            anchors.topMargin: 4
            onFileActivated: (path) => win.playFile(path)
        }

        PlayerView {
            id: playerView
            visible: win.inPlayer
            library: library
            currentPath: win.currentPath
            panelVisible: win.panelVisible && win.chromeShown
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: sidebar.visible ? sidebar.right : parent.left
            anchors.right: parent.right
            onFileActivated: (path) => win.playFile(path)
            onContextRequested: (x, y) => menu.openAt(x, y, win.contextEntries())
            onFullscreenToggled: win.toggleFullscreen()
        }
    }

    ControlBar {
        id: controlBar
        player: win.player
        visible: win.barShown
        height: visible ? Theme.controlBarHeight : 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        onPreviousRequested: win.previousItem()
        onNextRequested: win.nextItem()
        onAudioMenuRequested: (x, y) => menu.openAt(x, y - 260, win.audioEntries())
        onSubtitleMenuRequested: (x, y) => menu.openAt(x, y - 260, win.subtitleEntries())
        onSettingsRequested: settings.open()
        onPanelToggled: win.panelVisible = !win.panelVisible
    }

    // Auto-hide the chrome in fullscreen when the mouse is idle.
    Timer {
        id: idleTimer
        interval: 2500
        onTriggered: if (win.fullscreen && win.player.playing) win.chromeAwake = false
    }
    HoverHandler {
        onPointChanged: { win.chromeAwake = true; idleTimer.restart() }
    }

    Connections {
        target: win.player
        function onEndedChanged() { if (win.player.ended) win.nextItem() }
    }

    // ---- window edges for resizing ---------------------------------------

    component Edge: MouseArea {
        property int edges: 0
        visible: win.visibility === Window.Windowed
        hoverEnabled: true
        onPressed: win.startSystemResize(edges)
    }
    Edge { edges: Qt.LeftEdge; width: 5; anchors { left: parent.left; top: parent.top; bottom: parent.bottom; topMargin: 8; bottomMargin: 8 } cursorShape: Qt.SizeHorCursor }
    Edge { edges: Qt.RightEdge; width: 5; anchors { right: parent.right; top: parent.top; bottom: parent.bottom; topMargin: 8; bottomMargin: 8 } cursorShape: Qt.SizeHorCursor }
    Edge { edges: Qt.TopEdge; height: 5; anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8 } cursorShape: Qt.SizeVerCursor }
    Edge { edges: Qt.BottomEdge; height: 5; anchors { bottom: parent.bottom; left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8 } cursorShape: Qt.SizeVerCursor }
    Edge { edges: Qt.LeftEdge | Qt.TopEdge; width: 8; height: 8; anchors { left: parent.left; top: parent.top } cursorShape: Qt.SizeFDiagCursor }
    Edge { edges: Qt.RightEdge | Qt.TopEdge; width: 8; height: 8; anchors { right: parent.right; top: parent.top } cursorShape: Qt.SizeBDiagCursor }
    Edge { edges: Qt.LeftEdge | Qt.BottomEdge; width: 8; height: 8; anchors { left: parent.left; bottom: parent.bottom } cursorShape: Qt.SizeBDiagCursor }
    Edge { edges: Qt.RightEdge | Qt.BottomEdge; width: 8; height: 8; anchors { right: parent.right; bottom: parent.bottom } cursorShape: Qt.SizeFDiagCursor }

    // ---- popups and dialogs ----------------------------------------------

    ContextMenu { id: menu }
    SettingsDialog { id: settings }

    FileDialog {
        id: filePicker
        title: "Open File"
        nameFilters: ["Media files (*.mp4 *.mkv *.avi *.mov *.webm *.flv *.wmv *.m4v *.mpg *.mpeg *.ts *.mp3 *.flac *.wav *.ogg *.opus *.m4a *.aac)", "All files (*)"]
        onAccepted: win.playFile(win.localPath(selectedFile))
    }
    FolderDialog {
        id: folderPicker
        title: "Open Folder"
        onAccepted: {
            library.openFolder(win.localPath(selectedFolder))
            win.inPlayer = false
        }
    }
    FileDialog {
        id: subtitlePicker
        title: "Add Subtitle File"
        nameFilters: ["Subtitles (*.srt *.ass *.ssa *.sub *.vtt)", "All files (*)"]
        onAccepted: win.player.loadSubtitleFile(selectedFile)
    }

    Popup {
        id: streamDialog
        parent: Overlay.overlay
        modal: true
        focus: true
        anchors.centerIn: parent
        width: 480
        height: 170
        padding: 20
        Overlay.modal: Rectangle { color: "#99000000" }
        background: Rectangle { radius: 12; color: Theme.surface; border.color: Theme.divider }
        onOpened: streamInput.forceActiveFocus()

        Column {
            anchors.fill: parent
            spacing: 14
            Text {
                text: "Open Network Stream"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 15
            }
            Rectangle {
                width: parent.width
                height: 38
                radius: 6
                color: Theme.field
                TextInput {
                    id: streamInput
                    anchors.fill: parent
                    anchors.margins: 10
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    clip: true
                    selectByMouse: true
                    onAccepted: openButton.go()
                    Text {
                        visible: !streamInput.text
                        anchors.verticalCenter: parent.verticalCenter
                        text: "http://, rtsp://, or any network address"
                        color: Theme.textFaint
                        font: streamInput.font
                    }
                }
            }
            Rectangle {
                id: openButton
                function go() { win.playUrl(streamInput.text); streamDialog.close() }
                width: 90
                height: 34
                radius: 6
                color: Theme.accent
                anchors.right: parent.right
                Text { anchors.centerIn: parent; text: "Open"; color: "#0f0f0f"; font.family: Theme.font; font.pixelSize: Theme.fontSize; font.weight: Font.DemiBold }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: openButton.go() }
            }
        }
    }

    Popup {
        id: aboutDialog
        parent: Overlay.overlay
        modal: true
        anchors.centerIn: parent
        width: 380
        height: 150
        padding: 20
        Overlay.modal: Rectangle { color: "#99000000" }
        background: Rectangle { radius: 12; color: Theme.surface; border.color: Theme.divider }
        Column {
            anchors.centerIn: parent
            spacing: 8
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "VLC Media Player"; color: Theme.text; font.family: Theme.font; font.pixelSize: 16 }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Redesign built with Qt Quick and libvlc"; color: Theme.textDim; font.family: Theme.font; font.pixelSize: 12 }
        }
    }

    // ---- keyboard ---------------------------------------------------------

    Shortcut { sequence: "Space"; enabled: !win.typing; onActivated: win.player.togglePause() }
    Shortcut { sequence: "S"; enabled: !win.typing; onActivated: win.player.stop() }
    Shortcut { sequence: "P"; enabled: !win.typing; onActivated: win.previousItem() }
    Shortcut { sequence: "N"; enabled: !win.typing; onActivated: win.nextItem() }
    Shortcut { sequence: "F"; enabled: !win.typing; onActivated: win.toggleFullscreen() }
    Shortcut { sequence: "M"; enabled: !win.typing; onActivated: win.player.muted = !win.player.muted }
    Shortcut { sequence: "Escape"; enabled: win.fullscreen; onActivated: win.showNormal() }
    Shortcut { sequence: "Left"; enabled: !win.typing; onActivated: win.player.skip(-5000) }
    Shortcut { sequence: "Right"; enabled: !win.typing; onActivated: win.player.skip(5000) }
    Shortcut { sequence: "Ctrl+Left"; onActivated: win.player.skip(-10000) }
    Shortcut { sequence: "Ctrl+Right"; onActivated: win.player.skip(10000) }
    Shortcut { sequence: "Up"; enabled: !win.typing; onActivated: win.player.volume = win.player.volume + 5 }
    Shortcut { sequence: "Down"; enabled: !win.typing; onActivated: win.player.volume = win.player.volume - 5 }
    Shortcut { sequence: "]"; onActivated: win.setRate(win.rate * 1.25) }
    Shortcut { sequence: "["; onActivated: win.setRate(win.rate / 1.25) }
    Shortcut { sequence: "="; onActivated: win.setRate(1) }
    Shortcut { sequence: "Ctrl+O"; onActivated: filePicker.open() }
    Shortcut { sequence: "Ctrl+F"; onActivated: folderPicker.open() }
    Shortcut { sequence: "Ctrl+N"; onActivated: streamDialog.open() }
    Shortcut { sequence: "Ctrl+P"; onActivated: settings.open() }
    Shortcut { sequence: "Ctrl+L"; onActivated: win.panelVisible = !win.panelVisible }
    Shortcut { sequence: "Ctrl+\\"; onActivated: win.uiHidden = !win.uiHidden }
    Shortcut { sequence: "Ctrl+Q"; onActivated: Qt.quit() }

    Component.onCompleted: {
        if (startupFile) playFile(startupFile)
    }
}
