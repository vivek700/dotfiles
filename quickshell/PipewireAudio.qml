import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

RowLayout {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    // Active port of the default sink, e.g. "analog-output-headphones"
    property string port: ""
    readonly property bool headphones: port.includes("headphone")

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    function volumePercent(node) {
        if (!node?.ready)
            return 0;
        const vol = node.audio?.volume;
        return isNaN(vol) ? 0 : Math.round(vol * 100);
    }

    function isMuted(node) {
        return node?.ready ? (node.audio?.muted ?? false) : false;
    }

    function toggleMute(node) {
        if (node?.ready)
            node.audio.muted = !node.audio.muted;
    }

    function adjustVolume(node, step) {
        if (!node?.ready)
            return;
        const vol = node.audio.volume;
        if (isNaN(vol))
            return;
        node.audio.volume = Math.max(0, Math.min(1, vol + step));
    }

    // Refresh the active port when the default sink changes
    onSinkChanged: portDebounce.restart()
    Component.onCompleted: portDebounce.restart()

    Process {
        id: portProc
        command: ["pactl", "--format=json", "list", "sinks"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const sinks = JSON.parse(this.text);
                    const s = sinks.find(x => x.name === root.sink?.name);
                    root.port = s?.active_port ?? "";
                } catch (e) {
                    root.port = "";
                }
            }
        }
    }

    // Debounce: several events can arrive at once
    Timer {
        id: portDebounce
        interval: 150
        onTriggered: {
            if (!portProc.running)
                portProc.exec(portProc.command);
        }
    }

    // Event-driven instead of polling
    Process {
        id: subProc
        command: ["pactl", "subscribe"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line.includes(" on sink #") || line.includes(" on server"))
                    portDebounce.restart();
            }
        }
        // Restart if pipewire-pulse restarts
        onExited: subRestart.start()
    }

    Timer {
        id: subRestart
        interval: 2000
        onTriggered: subProc.running = true
    }

    Text {
        id: sinkText
        readonly property bool muted: root.isMuted(root.sink)
        text: {
            const vol = root.volumePercent(root.sink);
            const icon = muted ? "\uf466" : root.headphones ? "\uf025" : vol < 33 ? "\uf027" : "\uf028";
            return icon + " " + vol + "% ";
        }
        color: muted ? Theme.muted : Theme.text
        font.pixelSize: Theme.fontSize
        font.family: Theme.font

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton)
                    root.toggleMute(root.sink);
                else
                    Quickshell.execDetached(["pavucontrol"]);
            }
            onWheel: event => root.adjustVolume(root.sink, event.angleDelta.y > 0 ? 0.01 : -0.01)
        }
    }

    Text {
        id: sourceText
        readonly property bool muted: root.isMuted(root.source)
        text: (muted ? "\uf131" : "\uf130") + " " + root.volumePercent(root.source) + "%"
        color: muted ? Theme.muted : Theme.text
        font.pixelSize: Theme.fontSize
        font.family: Theme.font

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton)
                    root.toggleMute(root.source);
                else
                    Quickshell.execDetached(["pavucontrol"]);
            }
            onWheel: event => root.adjustVolume(root.source, event.angleDelta.y > 0 ? 0.01 : -0.01)
        }
    }
}
