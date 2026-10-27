import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    width: label.width
    height: label.height

    property int memUsage: 0
    property bool showTip: false

    // All values in kB, straight from /proc/meminfo
    property real memTotal: 0
    property real memAvail: 0
    property real swapTotal: 0
    property real swapFree: 0
    property real memCached: 0

    function fmt(kb) {
        const gib = kb / 1048576;
        if (gib >= 1)
            return gib.toFixed(1) + " GiB";
        return Math.round(kb / 1024) + " MiB";
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onTextChanged: {
            const text = memFile.text();
            let total = 0;
            let avail = 0;
            let sTotal = 0;
            let sFree = 0;
            let cached = 0;

            for (const line of text.split("\n")) {
                if (line.startsWith("MemTotal:"))
                    total = Number(line.split(/\s+/)[1]);
                else if (line.startsWith("MemAvailable:"))
                    avail = Number(line.split(/\s+/)[1]);
                else if (line.startsWith("SwapTotal:"))
                    sTotal = Number(line.split(/\s+/)[1]);
                else if (line.startsWith("SwapFree:"))
                    sFree = Number(line.split(/\s+/)[1]);
                else if (line.startsWith("Cached:"))
                    cached = Number(line.split(/\s+/)[1]);
            }

            root.memTotal = total;
            root.memAvail = avail;
            root.swapTotal = sTotal;
            root.swapFree = sFree;
            root.memCached = cached;

            if (total > 0)
                root.memUsage = Math.round((1 - avail / total) * 100);
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: memFile.reload()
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
                    const used = root.memTotal - root.memAvail;
                    const swapUsed = root.swapTotal - root.swapFree;
                    const swap = root.swapTotal > 0 ? "Swap: " + root.fmt(swapUsed) + " / " + root.fmt(root.swapTotal) : "Swap: not enabled";
                    return "Used: " + root.fmt(used) + " / " + root.fmt(root.memTotal) + "\nCached: " + root.fmt(root.memCached) + "\nAvail: " + root.fmt(root.memAvail) + "\n" + swap;
                }
            }
        }
    }

    Text {
        id: label
        text: "\uefc5 " + String(root.memUsage).padStart(1) + "%"
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        color: Theme.accent

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: tipDelay.restart()
            onExited: {
                tipDelay.stop();
                root.showTip = false;
            }
        }
    }
}
