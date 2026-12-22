import Quickshell
import QtQuick.Layouts
import QtQuick

PanelWindow {
    id: bar
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 32
    // color: workspaces.currentHasWindows ? Theme.background : "transparent"
    color: "transparent"

    // Behavior on color {
    //     ColorAnimation {
    //         duration: 300
    //         easing.type: Easing.InOutQuad
    //     }
    // }

    //left side
    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Text {
            text: "\uf303" // Arch Icon
            font.family: Theme.font
            color: Theme.text
            font.pixelSize: Theme.fontSizeLg
            Layout.alignment: Qt.AlignVCenter
        }

        Workspaces {
            id: workspaces
        }
        WindowTitle {}
    }
    //center
    ClockWidget {
        anchors.centerIn: parent
    }
    // right side
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 17

        Clipboard {}
        IdleButton {}
        PipewireAudio {}
        Cpu {}
        Ram {}
        CpuTemp {}
        Notifications {}
        Tray {
            panelWindow: bar
        }
    }
}
