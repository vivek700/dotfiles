import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    width: label.width
    height: label.height

    property int count: 0
    property bool paused: false

    Process {
        id: countProc
        command: ["sh", "-c", "dunstctl count history"]
        stdout: SplitParser {
            onRead: line => {
                if (!line)
                    return;
                const n = parseInt(line.trim());
                root.count = isNaN(n) ? 0 : n;
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: pausedProc
        command: ["sh", "-c", "dunstctl is-paused"]
        stdout: SplitParser {
            onRead: line => {
                root.paused = line.trim() === "true";
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: historyProc
        command: ["sh", "-c", "dunstctl history-pop"]
        onExited: {
            countProc.running = false;
            countProc.running = true;
        }
    }

    Process {
        id: closeAllProc
        command: ["sh", "-c", "dunstctl close-all"]
        onExited: {
            countProc.running = false;
            countProc.running = true;
        }
    }

    Process {
        id: pauseProc
        command: ["sh", "-c", "dunstctl set-paused toggle"]
        onExited: {
            pausedProc.running = false;
            pausedProc.running = true;
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            countProc.running = false;
            countProc.running = true;
            pausedProc.running = false;
            pausedProc.running = true;
        }
    }

    Text {
        id: label
        leftPadding: 2
        rightPadding: -4
        text: root.paused ? "\uf1f6" : "\uf0f3"
        color: root.count > 0 ? Theme.accent : Theme.muted
        font.pixelSize: Theme.fontSize
        font.family: Theme.font

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) {
                    historyProc.running = false;
                    historyProc.running = true;
                } else if (mouse.button === Qt.RightButton) {
                    closeAllProc.running = false;
                    closeAllProc.running = true;
                } else {
                    pauseProc.running = false;
                    pauseProc.running = true;
                }
            }
        }
    }
}
