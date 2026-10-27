pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // colors
    readonly property color accent: "#f1668b"
    readonly property color accentDark: Qt.darker(accent, 1.4)
    readonly property color background: "#000000"
    readonly property color surface: "#000000"
    readonly property color text: "#cdd6f4"
    readonly property color muted: "#585b70"

    // font
    readonly property string font: "JetBrainsMono Nerd Font Propo"
    readonly property int fontSizeSm: 12
    readonly property int fontSize: 14
    readonly property int fontSizeLg: 18
}
