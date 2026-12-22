import QtQuick
import Quickshell
import Quickshell.Wayland

Text {
    id: root
    text: IdleState.inhibited ? "awake" : "idle"
    color: IdleState.inhibited ? Theme.accent : Theme.text
    font.family: Theme.font 

    IdleInhibitor {
        window: root.QsWindow.window
        enabled: IdleState.inhibited
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: IdleState.inhibited = !IdleState.inhibited
    }
}
