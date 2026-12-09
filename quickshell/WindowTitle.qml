import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

Rectangle {
    implicitWidth: row.implicitWidth + 12
    implicitHeight: row.implicitHeight + 6
    color: "transparent"
    border.width: 1
    border.color: Theme.accentDark
    radius: 4

    RowLayout {
        id: row
        anchors.centerIn: parent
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
}
