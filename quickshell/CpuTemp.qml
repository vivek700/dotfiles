import QtQuick
import Quickshell.Io

Item {
    id: root
    width: label.width
    height: label.height

    property int temp: 0

    FileView {
        id: tempFile
        path: "/sys/class/thermal/thermal_zone1/temp"
        onTextChanged: {
            const raw = parseInt(tempFile.text());
            if (!isNaN(raw))
                root.temp = Math.round(raw / 1000);
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: tempFile.reload()
    }

    Text {
        id: label
        text: "\uf2c9 " + String(root.temp).padStart(2) + "°C"
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        color: Theme.accent
    }
}
