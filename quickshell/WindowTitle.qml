import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

RowLayout {
    spacing: 6
    Text {
        Layout.maximumWidth: 180
        text: Hyprland.activeToplevel?.title ?? ""
        color: Theme.text
        font.pixelSize: Theme.fontSize
        font.family: Theme.font
        maximumLineCount: 1
        elide: Text.ElideRight
        Layout.alignment: Qt.AlignVCenter
    }
}
