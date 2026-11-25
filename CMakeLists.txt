cmake_minimum_required(VERSION 3.21)
project(VLCRedesign VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Core Gui Quick QuickControls2 Qml)

# libvlc: use pkg-config on Linux/macOS. On Windows, set VLC_SDK to the
# folder that contains the "include" and "lib" directories of the VLC SDK.
find_package(PkgConfig QUIET)
if(PkgConfig_FOUND)
    pkg_check_modules(LIBVLC IMPORTED_TARGET libvlc)
endif()

qt_add_executable(vlc_redesign
    src/main.cpp
    src/VlcPlayer.cpp
    src/VlcPlayer.h
    src/LibraryModel.cpp
    src/LibraryModel.h
    src/AppSettings.cpp
    src/AppSettings.h
)

set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(vlc_redesign
    URI VLC
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/Theme.qml
        qml/Icon.qml
        qml/TitleBar.qml
        qml/Sidebar.qml
        qml/LibraryView.qml
        qml/PlayerView.qml
        qml/ControlBar.qml
        qml/SeekBar.qml
        qml/VolumeBar.qml
        qml/SettingsDialog.qml
        qml/ContextMenu.qml
        qml/ToggleSwitch.qml
        qml/SegmentedControl.qml
)

target_link_libraries(vlc_redesign PRIVATE
    Qt6::Core Qt6::Gui Qt6::Quick Qt6::QuickControls2 Qt6::Qml)

if(TARGET PkgConfig::LIBVLC)
    target_link_libraries(vlc_redesign PRIVATE PkgConfig::LIBVLC)
elseif(DEFINED VLC_SDK)
    target_include_directories(vlc_redesign PRIVATE "${VLC_SDK}/include")
    target_link_directories(vlc_redesign PRIVATE "${VLC_SDK}/lib")
    target_link_libraries(vlc_redesign PRIVATE libvlc libvlccore)
else()
    message(FATAL_ERROR "libvlc not found. Install libvlc-dev, or pass -DVLC_SDK=<path to VLC SDK>.")
endif()

if(WIN32)
    set_target_properties(vlc_redesign PROPERTIES WIN32_EXECUTABLE ON)
endif()

target_include_directories(vlc_redesign PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
set_target_properties(vlc_redesign PROPERTIES OUTPUT_NAME "VLCMediaPlayer2.0")
