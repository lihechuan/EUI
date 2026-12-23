import EUI 1.0
import QtQuick 2.15

Item {
    id: control
    default property alias content: body.data

    property Item handle: null
    property bool bounded: true
    property bool vertical: true
    property bool horizontal: true
    property rect bounds: parent ? Qt.rect(0, 0, parent.width, parent.height) : Qt.rect(0, 0, width, height)

    readonly property bool dragging: area.drag.active

    signal dropped(real x, real y)

    function moveTo(left, top) {
        if (!enabled || !isFinite(left) || !isFinite(top))
            return false
        if (horizontal)
            x = bounded ? Math.max(bounds.x, Math.min(bounds.x + bounds.width - width, left)) : left
        if (vertical)
            y = bounded ? Math.max(bounds.y, Math.min(bounds.y + bounds.height - height, top)) : top
        return true
    }

    implicitHeight: 80
    implicitWidth: 150

    MouseArea {
        id: area

        anchors.fill: parent
        drag.target: control
        parent: control.handle || control
        drag.minimumX: control.bounded ? control.bounds.x : -Infinity
        drag.minimumY: control.bounded ? control.bounds.y : -Infinity
        enabled: control.enabled && (control.vertical || control.horizontal)
        cursorShape: control.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        drag.axis: control.horizontal && control.vertical ? Drag.XAndYAxis
            : control.vertical ? Drag.YAxis : Drag.XAxis
        drag.maximumX: control.bounded ? Math.max(control.bounds.x,
            control.bounds.x + control.bounds.width - control.width) : Infinity
        drag.maximumY: control.bounded ? Math.max(control.bounds.y,
            control.bounds.y + control.bounds.height - control.height) : Infinity

        onReleased: if (drag.active)
            control.dropped(control.x, control.y)
    }
    Item {
        id: body

        anchors.fill: parent
    }
}
