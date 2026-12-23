import EUI 1.0
import QtQuick 2.15

Item {
    id: control
    default property alias content: body.data

    property int handleSize: 6
    property real minimumWidth: 48
    property real minimumHeight: 32
    property real maximumWidth: Infinity
    property real maximumHeight: Infinity
    property int edges: Qt.RightEdge | Qt.BottomEdge

    signal resized(real width, real height)
    signal resizeFinished(real width, real height)

    function resizeTo(w, h) {
        if (!enabled || !isFinite(w) || !isFinite(h) || maximumWidth < minimumWidth
                || maximumHeight < minimumHeight || maximumWidth < 0 || maximumHeight < 0)
            return false
        width = Math.max(0, minimumWidth, Math.min(maximumWidth, w))
        height = Math.max(0, minimumHeight, Math.min(maximumHeight, h))
        resized(width, height)
        return true
    }

    implicitWidth: 240
    implicitHeight: 140

    Item {
        id: body

        clip: true
        anchors.fill: parent
    }
    Repeater {
        model: [Qt.LeftEdge, Qt.TopEdge, Qt.RightEdge, Qt.BottomEdge, Qt.RightEdge | Qt.BottomEdge]
        delegate: MouseArea {
            id: edge

            property point start
            property rect initial

            readonly property bool topSide: !!(modelData & Qt.TopEdge)
            readonly property bool leftSide: !!(modelData & Qt.LeftEdge)
            readonly property bool vertical: topSide || !!(modelData & Qt.BottomEdge)
            readonly property bool horizontal: leftSide || !!(modelData & Qt.RightEdge)
            readonly property int grip: Math.max(1, control.handleSize) * (vertical && horizontal ? 2 : 1)

            hoverEnabled: true
            preventStealing: true
            height: vertical ? grip : control.height
            width: horizontal ? grip : control.width
            visible: (control.edges & modelData) === modelData
            y: topSide || !vertical ? 0 : control.height - height
            x: leftSide || !horizontal ? 0 : control.width - width
            cursorShape: vertical && horizontal ? Qt.SizeFDiagCursor : vertical ? Qt.SizeVerCursor : Qt.SizeHorCursor

            onReleased: control.resizeFinished(control.width, control.height)
            onPressed: function(mouse) {
                initial = Qt.rect(control.x, control.y, control.width, control.height)
                start = mapToItem(control.parent, mouse.x, mouse.y)
            }
            onPositionChanged: function(mouse) {
                if (!pressed)
                    return
                const p = mapToItem(control.parent, mouse.x, mouse.y)
                const dx = horizontal ? p.x - start.x : 0
                const dy = vertical ? p.y - start.y : 0
                if (!control.resizeTo(initial.width + (leftSide ? -dx : dx), initial.height + (topSide ? -dy : dy)))
                    return
                if (leftSide)
                    control.x = initial.x + initial.width - control.width
                if (topSide)
                    control.y = initial.y + initial.height - control.height
            }

            Rectangle {
                radius: 2
                anchors.fill: parent
                color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                opacity: edge.containsMouse ? 0.6 : edge.vertical && edge.horizontal ? 0.35 : 0
            }
        }
    }
}
