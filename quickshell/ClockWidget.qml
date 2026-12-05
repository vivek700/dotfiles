import QtQuick
import Quickshell

Item {
    id: root
    property bool displayDate: false
    width: clockText.implicitWidth
    height: parent.height

    function shiftMonth(delta) {
        const d = new Date(calWidget.currentYear, calWidget.currentMonth + delta, 1);
        calWidget.currentMonth = d.getMonth();
        calWidget.currentYear = d.getFullYear();
    }

    function resetMonth() {
        const now = new Date();
        calWidget.currentMonth = now.getMonth();
        calWidget.currentYear = now.getFullYear();
    }

    Text {
        id: clockText
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: Theme.accent
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.features: ({
                "tnum": 1
            })
        text: root.displayDate ? Time.date : Time.time
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hover.hovered) {
                delayTimer.start();
            } else {
                delayTimer.stop();
                showAnim.stop();
                calendarPopup.visible = false;
                calWidget.opacity = 0;
                calWidget.scale = 0.9;
                root.resetMonth();
            }
        }
    }

    Timer {
        id: delayTimer
        interval: 500
        onTriggered: {
            calendarPopup.visible = true;
            showAnim.restart();
        }
    }

    ParallelAnimation {
        id: showAnim
        NumberAnimation {
            target: calWidget
            property: "opacity"
            from: 0
            to: 1
            duration: 200
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: calWidget
            property: "scale"
            from: 0.9
            to: 1
            duration: 200
            easing.type: Easing.OutQuad
        }
    }

    MouseArea {
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent
        onWheel: event => {
            if (event.angleDelta.y !== 0)
                root.shiftMonth(event.angleDelta.y < 0 ? 1 : -1);
        }
        onClicked: root.displayDate = !root.displayDate
    }

    PopupWindow {
        id: calendarPopup
        visible: false
        anchor.item: clockText
        anchor.margins.top: 22
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        implicitWidth: 300
        implicitHeight: 230
        color: "transparent"

        CalendarWidget {
            id: calWidget
            anchors.fill: parent
            opacity: 0
            scale: 0.9
            transformOrigin: Item.Top
        }
    }
}
