# VLC Redesign (Qt 6 + libvlc)

C++ app with a Qt Quick (QML) interface built from the Figma redesign.
Playback is done by libvlc, so decoding speed is the same as VLC itself.

## Build on Linux (Ubuntu / Debian)

    sudo apt install cmake ninja-build qt6-base-dev qt6-declarative-dev \
        qml6-module-qtquick-controls qml6-module-qtquick-dialogs \
        qml6-module-qtquick-shapes qml6-module-qtquick-layouts \
        qml6-module-qtquick-window qml6-module-qtqml-workerscript \
        libvlc-dev vlc-plugin-base
    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
    cmake --build build
    ./build/vlc_redesign [file]

## Build on Windows or macOS

Install Qt 6.4 or newer and the VLC SDK, then:

    cmake -S . -B build -DVLC_SDK=<folder with include and lib>
    cmake --build build --config Release

On Windows, copy libvlc.dll, libvlccore.dll and VLC's plugins folder next to the exe.

## Layout

    src/VlcPlayer.*      libvlc wrapper that draws frames in Qt Quick
    src/LibraryModel.*   folder browser model
    src/AppSettings.*    saved settings
    qml/                 screens and components from the design

## Known gaps

Thumbnails are placeholders, Record is disabled, only the General settings page is built.
