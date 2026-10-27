pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray

RowLayout {
    id: root
    spacing: 6
    property var panelWindow

    Repeater {
        model: SystemTray.items
        delegate: Image {
            id: trayIcon
            required property SystemTrayItem modelData
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            sourceSize.width: 18
            sourceSize.height: 18
            fillMode: Image.PreserveAspectFit
            source: modelData.icon
            // MouseArea unchanged

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                onClicked: mouse => {
                    const item = trayIcon.modelData;
                    if (mouse.button === Qt.MiddleButton) {
                        item.secondaryActivate();
                    } else if (mouse.button === Qt.RightButton || item.onlyMenu) {
                        if (item.hasMenu) {
                            const pos = trayIcon.mapToItem(null, 0, trayIcon.height);
                            item.display(root.panelWindow, pos.x, pos.y);
                        }
                    } else {
                        item.activate();
                    }
                }

                onWheel: event => trayIcon.modelData.scroll(event.angleDelta.y, false)
            }
        }
    }
}
