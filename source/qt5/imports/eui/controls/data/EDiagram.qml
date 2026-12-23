import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: control

    property real zoom: 1
    property var edges: []
    property var nodes: []
    property int gridSize: 12
    property var selection: []
    property int nodeHeight: 44
    property int nodeWidth: 110
    property bool editable: true
    property Component nodeDelegate: null

    readonly property bool canUndo: history.stack.length > 0
    readonly property real scaleFactor: isFinite(zoom) ? Math.max(0.2, Math.min(4, zoom)) : 1
    readonly property var items: Array.isArray(nodes) ? nodes.filter(function(node) {
        return node && node.id !== undefined && Number.isFinite(node.x) && Number.isFinite(node.y)
    }) : []

    signal connected(var from, var to)
    signal edited(var nodes, var edges)

    function save() {
        return JSON.stringify({nodes: nodes, edges: edges})
    }

    function nodeFor(id) {
        return items.find(function(node) { return node.id === id })
    }

    function commit(points, links) {
        if (!editable || !enabled)
            return false
        history.stack = history.stack.slice(-99).concat([{nodes: nodes, edges: edges}])
        nodes = points
        edges = links
        edited(nodes, edges)
        return true
    }

    function undo() {
        if (!enabled || !editable || !canUndo)
            return false
        const stack = history.stack.slice()
        const entry = stack.pop()
        history.stack = stack
        nodes = entry.nodes
        edges = entry.edges
        selection = []
        edited(nodes, edges)
        return true
    }

    function selectRect(rect) {
        const ids = []
        for (const node of items) {
            if (node.x < rect.x + rect.width && node.x + nodeWidth > rect.x
                && node.y < rect.y + rect.height && node.y + nodeHeight > rect.y)
                ids.push(node.id)
        }
        selection = ids
        return ids
    }

    function addNode(node) {
        if (!node || node.id === undefined || node.id === null || nodeFor(node.id)
            || !Number.isFinite(node.x) || !Number.isFinite(node.y))
            return false
        return commit(items.concat([Object.assign({}, node)]), Array.isArray(edges) ? edges : [])
    }

    function connectNodes(from, to) {
        if (!nodeFor(from) || !nodeFor(to) || from === to || !Array.isArray(edges)
            || edges.some(function(edge) { return edge && edge.from === from && edge.to === to }))
            return false
        if (!commit(items, edges.concat([{from: from, to: to}])))
            return false
        connected(from, to)
        return true
    }

    function moveNode(id, x, y) {
        const original = nodeFor(id)
        if (!original || original.locked || !Number.isFinite(x) || !Number.isFinite(y))
            return false
        const step = Math.max(1, gridSize)
        return commit(items.map(function(node) {
            return node.id !== id ? node : Object.assign({}, node, {
                x: Math.max(0, Math.round(x / step) * step),
                y: Math.max(0, Math.round(y / step) * step)
            })
        }), edges)
    }

    function removeSelected() {
        if (!Array.isArray(selection) || !selection.length || !Array.isArray(edges))
            return false
        const next = items.filter(function(node) { return selection.indexOf(node.id) < 0 })
        if (next.length === items.length)
            return false
        const links = edges.filter(function(edge) {
            return edge && selection.indexOf(edge.from) < 0 && selection.indexOf(edge.to) < 0
        })
        if (!commit(next, links))
            return false
        selection = []
        return true
    }

    radius: 6
    clip: true
    border.width: 1
    implicitWidth: 620
    implicitHeight: 300
    activeFocusOnTab: true
    color: EPaletteManager.ThemePalette.surfaceComponent(ETheme.dark)
    border.color: EPaletteManager.ThemePalette.borderDefault(ETheme.dark)

    Keys.onDeletePressed: removeSelected()
    Keys.onPressed: function(event) {
        if (event.matches(StandardKey.Undo))
            event.accepted = undo()
    }

    QtObject {
        id: history

        property var stack: []
        property var origin: null
    }
    MouseArea {
        id: rubber

        property point start
        property point cursor

        readonly property rect area: Qt.rect(Math.min(start.x, cursor.x), Math.min(start.y, cursor.y),
            Math.abs(cursor.x - start.x), Math.abs(cursor.y - start.y))

        anchors.fill: parent
        preventStealing: true

        onPositionChanged: function(mouse) {
            if (pressed)
                cursor = Qt.point(mouse.x, mouse.y)
        }
        onPressed: function(mouse) {
            control.forceActiveFocus()
            history.origin = null
            start = Qt.point(mouse.x, mouse.y)
            cursor = start
        }
        onReleased: {
            const f = control.scaleFactor
            control.selectRect(Qt.rect(area.x / f, area.y / f, area.width / f, area.height / f))
        }
        onWheel: function(wheel) {
            control.zoom = Math.max(0.2, Math.min(4, control.scaleFactor * (wheel.angleDelta.y > 0 ? 1.1 : 1 / 1.1)))
        }
    }
    Item {
        id: stage

        scale: control.scaleFactor
        width: control.width / scale
        transformOrigin: Item.TopLeft
        height: control.height / scale

        Canvas {
            id: links

            readonly property var inputs: [control.edges, control.items, control.nodeWidth, control.nodeHeight,
                control.gridSize, control.scaleFactor, width, height, ETheme.dark]

            anchors.fill: parent

            onInputsChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                const step = Math.max(12, control.gridSize)
                ctx.fillStyle = ETheme.dark ? "#464c58" : "#d6dfe9"
                for (let x = step; x < width; x += step) {
                    for (let y = step; y < height; y += step)
                        ctx.fillRect(x, y, 1.4, 1.4)
                }
                ctx.lineWidth = 2
                ctx.strokeStyle = EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                if (!Array.isArray(control.edges))
                    return
                for (const edge of control.edges) {
                    const a = edge && control.nodeFor(edge.from)
                    const b = edge && control.nodeFor(edge.to)
                    if (!a || !b)
                        continue
                    const ax = a.x + control.nodeWidth
                    const ay = a.y + control.nodeHeight / 2
                    const bx = b.x
                    const by = b.y + control.nodeHeight / 2
                    const reach = Math.max(26, Math.abs(ax - bx) * 0.5)
                    ctx.beginPath()
                    ctx.moveTo(ax, ay)
                    ctx.bezierCurveTo(ax + reach, ay, bx - reach, by, bx, by)
                    ctx.stroke()
                }
            }
        }
        Repeater {
            model: control.items.length

            ERectangle {
                id: nodeCard

                readonly property var node: control.items[index] || ({})
                readonly property bool selected: Array.isArray(control.selection)
                    && control.selection.indexOf(node.id) >= 0

                radius: 8
                x: node.x + handle.dx
                y: node.y + handle.dy
                width: control.nodeWidth
                height: control.nodeHeight
                border.width: selected ? 2 : 1
                border.color: selected ? EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                    : EPaletteManager.ThemePalette.borderDefault(ETheme.dark)

                EText {
                    elide: Text.ElideRight
                    visible: !custom.active
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    width: Math.max(0, parent.width - 16)
                    horizontalAlignment: Text.AlignHCenter
                    text: String(nodeCard.node.label || nodeCard.node.id)
                }
                Loader {
                    id: custom

                    property var node: nodeCard.node

                    anchors.fill: parent
                    active: !!control.nodeDelegate
                    sourceComponent: control.nodeDelegate
                }
                MouseArea {
                    id: handle

                    property real dx: 0
                    property real dy: 0
                    property point origin

                    anchors.fill: parent
                    preventStealing: true
                    cursorShape: Qt.SizeAllCursor

                    onCanceled: {
                        dx = 0
                        dy = 0
                    }
                    onReleased: {
                        if (dx || dy)
                            control.moveNode(nodeCard.node.id, nodeCard.x, nodeCard.y)
                        dx = 0
                        dy = 0
                    }
                    onPressed: function(mouse) {
                        control.forceActiveFocus()
                        control.selection = [nodeCard.node.id]
                        origin = mapToItem(stage, mouse.x, mouse.y)
                    }
                    onPositionChanged: function(mouse) {
                        if (pressed && control.editable && !nodeCard.node.locked) {
                            const pt = mapToItem(stage, mouse.x, mouse.y)
                            dx = pt.x - origin.x
                            dy = pt.y - origin.y
                        }
                    }
                }
                Repeater {
                    model: 2

                    Rectangle {
                        radius: 6
                        width: 12
                        height: 12
                        border.width: 2
                        y: nodeCard.height / 2 - 6
                        x: (index ? nodeCard.width : 0) - 6
                        border.color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                        color: history.origin === nodeCard.node.id && index === 1 ? border.color : nodeCard.color

                        MouseArea {
                            anchors.margins: -3
                            anchors.fill: parent
                            enabled: control.editable
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                if (index === 1)
                                    history.origin = nodeCard.node.id
                                else if (history.origin !== null) {
                                    control.connectNodes(history.origin, nodeCard.node.id)
                                    history.origin = null
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Rectangle {
        opacity: 0.25
        x: rubber.area.x
        y: rubber.area.y
        visible: rubber.pressed
        width: rubber.area.width
        height: rubber.area.height
        color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
    }
}
