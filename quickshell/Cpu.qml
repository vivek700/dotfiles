import QtQuick
import Quickshell.Io

Item {
    id: root
    width: label.width
    height: label.height

    property real prevIdle: 0
    property real prevTotal: 0
    property int usage: 0
    property bool primed: false

    FileView {
        id: statFile
        path: "/proc/stat"
        onTextChanged: {
            const text = statFile.text();
            const line = text.split("\n")[0];
            if (!line || !line.startsWith("cpu"))
                return;

            const parts = line.trim().split(/\s+/);
            const idle = Number(parts[4]) + Number(parts[5]);
            const total = parts.slice(1, 9).reduce((a, b) => a + Number(b), 0);

            if (!root.primed) {
                root.primed = true;
                root.prevIdle = idle;
                root.prevTotal = total;
                root.usage = total > 0 ? Math.round((1 - idle / total) * 100) : 0;
                return;
            }

            const diffIdle = idle - root.prevIdle;
            const diffTotal = total - root.prevTotal;
            if (diffTotal > 0)
                root.usage = Math.round((1 - diffIdle / diffTotal) * 100);

            root.prevIdle = idle;
            root.prevTotal = total;
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: statFile.reload()
    }

    Text {
        id: label
        text: "\uf4bc " + String(root.usage).padStart(1) + "%"
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        color: Theme.accent
    }
}
