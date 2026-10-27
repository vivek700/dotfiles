pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Item {
    id: root
    width: label.width
    height: label.height

    property var items: []

    function copyEntry(entry) {
        if (!entry || copyProc.running)
            return;
        const id = entry.split("\t")[0];
        copyProc.exec(["bash", "-c", "set -o pipefail; cliphist decode \"$1\" | wl-copy || notify-send 'Clipboard copy failed'", "bash", id]);
        picker.visible = false;
    }

    function displayText(line) {
        const t = line.replace(/^\d+\t/, "").replace(/\s+/g, " ");
        const m = t.match(/^\[\[ binary data ([\d.]+ \w+) (\w+) (\d+x\d+) \]\]$/);
        if (m)
            return "🖼 Image · " + m[2].toUpperCase() + " " + m[3] + " · " + m[1];
        return t;
    }

    function toggle() {
        if (picker.visible)
            picker.visible = false;
        else if (!listProc.running)
            listProc.exec(listProc.command);
    }

    GlobalShortcut {
        appid: "quickshell"
        name: "clipboard"
        onPressed: root.toggle()
    }

    Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.items = this.text.split("\n").filter(l => l.length > 0);
                list.currentIndex = 0;
                picker.visible = true;
                panel.forceActiveFocus();
            }
        }
        onExited: code => {
            if (code !== 0) {
                root.items = [];
                notifyProc.exec(["notify-send", "Clipboard list failed"]);
            }
        }
    }

    Process {
        id: notifyProc
    }

    Process {
        id: copyProc
    }
    Process {
        id: clearProc
        command: ["cliphist", "wipe"]
        onExited: code => {
            if (code === 0) {
                root.items = [];
                picker.visible = false;
                notifyProc.exec(["notify-send", "Clipboard Cleared"]);
            } else {
                notifyProc.exec(["notify-send", "Clipboard clear failed"]);
            }
        }
    }

    PopupWindow {
        id: picker
        visible: false
        anchor.item: label
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: label.height + 4
        implicitWidth: 500
        implicitHeight: 400
        color: "transparent"
        grabFocus: true

        Rectangle {
            id: panel
            anchors.fill: parent
            color: Theme.background
            border.width: 2
            radius: 8
            border.color: Theme.accent
            focus: true

            Keys.onEscapePressed: picker.visible = false
            Keys.onReturnPressed: root.copyEntry(list.currentItem ? list.currentItem.modelData : null)
            Keys.onEnterPressed: root.copyEntry(list.currentItem ? list.currentItem.modelData : null)

            Keys.onUpPressed: {
                list.decrementCurrentIndex();
                list.positionViewAtIndex(list.currentIndex, ListView.Contain);
            }
            Keys.onDownPressed: {
                list.incrementCurrentIndex();
                list.positionViewAtIndex(list.currentIndex, ListView.Contain);
            }

            ListView {
                id: list
                anchors.fill: parent
                anchors.margins: 8
                anchors.rightMargin: 4
                clip: true
                model: root.items
                spacing: 4
                currentIndex: 0
                highlightMoveDuration: 0

                delegate: Rectangle {
                    id: row
                    required property string modelData
                    required property int index
                    width: ListView.view.width - 10
                    height: 32
                    radius: 4
                    color: index === list.currentIndex ? Theme.accentDark : "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        text: root.displayText(row.modelData)
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: list.currentIndex = row.index
                        onClicked: root.copyEntry(row.modelData)
                    }
                }
                ScrollBar.vertical: ScrollBar {
                    policy: list.contentHeight > list.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
                    contentItem: Rectangle {
                        implicitWidth: 4
                        radius: 3
                        color: Theme.accent
                        opacity: 0.6
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root.items.length === 0
                text: "Clipboard is empty"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }
        }
    }

    Text {
        id: label
        text: "\udb84\ude68"
        color: Theme.accent
        font.pixelSize: Theme.fontSize
        font.family: Theme.font

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) {
                    root.toggle();
                } else if (!clearProc.running) {
                    clearProc.exec(clearProc.command);
                }
            }
        }
    }
}
