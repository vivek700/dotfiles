import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    width: label.width
    height: label.height

    property int count: 0
    property bool paused: false
    property bool showTip: false

    function refresh() {
        if (!countProc.running)
            countProc.exec(countProc.command);
        if (!pausedProc.running)
            pausedProc.exec(pausedProc.command);
    }

    Process {
        id: countProc
        command: ["dunstctl", "count", "history"]
        stdout: SplitParser {
            onRead: line => root.count = parseInt(line.trim(), 10) || 0
        }
        onExited: code => {
            if (code !== 0)
                root.count = 0;
        }
    }

    Process {
        id: pausedProc
        command: ["dunstctl", "is-paused"]
        stdout: SplitParser {
            onRead: line => root.paused = line.trim() === "true"
        }
        onExited: code => {
            if (code !== 0)
                root.paused = false;
        }
    }

    Process {
        id: historyProc
        command: ["dunstctl", "history-pop"]
        onExited: root.refresh()
    }

    Process {
        id: closeAllProc
        command: ["dunstctl", "close-all"]
        onExited: root.refresh()
    }

    Process {
        id: pauseProc
        command: ["dunstctl", "set-paused", "toggle"]
        onExited: root.refresh()
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    // Short delay so the tooltip doesn't flicker on quick mouse passes
    Timer {
        id: tipDelay
        interval: 400
        onTriggered: root.showTip = true
    }

    PopupWindow {
        id: tip
        visible: root.showTip
        anchor.item: label
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: label.height + 4
        implicitWidth: tipText.implicitWidth + 20
        implicitHeight: tipText.implicitHeight + 16
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: Theme.background
            border.width: 2
            border.color: Theme.accent
            radius: 8

            Text {
                id: tipText
                anchors.centerIn: parent
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                text: {
                    const n = root.count === 0 ? "No notifications" : root.count + (root.count === 1 ? " notification" : " notifications");
                    const state = root.paused ? "Do not disturb: on" : "Do not disturb: off";
                    return n + "\n" + state + "\n\nLeft: restore last\nRight: clear all\nMiddle: toggle pause";
                }
            }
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
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

            onEntered: tipDelay.restart()
            onExited: {
                tipDelay.stop();
                root.showTip = false;
            }

            onClicked: mouse => {
                root.showTip = false;
                if (mouse.button === Qt.LeftButton) {
                    if (!historyProc.running)
                        historyProc.exec(historyProc.command);
                } else if (mouse.button === Qt.RightButton) {
                    if (!closeAllProc.running)
                        closeAllProc.exec(closeAllProc.command);
                } else {
                    if (!pauseProc.running)
                        pauseProc.exec(pauseProc.command);
                }
            }
        }
    }
}
