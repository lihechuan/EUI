import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property real penWidth: 2
    property color penColor: EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
    property color backgroundColor: EPaletteManager.ThemePalette.surfaceComponent(ETheme.dark)

    readonly property int strokeCount: paper.strokes.length
    readonly property bool drawing: paper.activeStroke !== null
    readonly property bool empty: strokeCount === 0 && !drawing

    signal changed()
    signal exported(bool success, string path)

    function clear() {
        if (!enabled || empty)
            return false
        paper.activeStroke = null
        paper.strokes = []
        changed()
        return true
    }

    function undo() {
        if (!enabled || !strokeCount || drawing)
            return false
        paper.strokes = paper.strokes.slice(0, -1)
        changed()
        return true
    }

    function endStroke() {
        if (!drawing)
            return false
        paper.strokes = paper.strokes.concat([paper.activeStroke])
        paper.activeStroke = null
        changed()
        return true
    }

    function addPoint(x, y) {
        const point = pointAt(x, y)
        if (!enabled || !drawing || !point)
            return false
        paper.activeStroke.points.push(point)
        paper.requestPaint()
        return true
    }

    function exportImage(path) {
        if (!enabled || !paper.available || empty || drawing || paper.pending || !/\.png$/i.test(path))
            return false
        paper.pending = path
        paper.requestPaint()
        return true
    }

    function beginStroke(x, y) {
        const point = pointAt(x, y)
        if (!enabled || drawing || !point || !isFinite(penWidth) || penWidth <= 0)
            return false
        paper.activeStroke = {points: [point], color: penColor, size: penWidth}
        return true
    }

    function pointAt(x, y) {
        if (!Number.isFinite(x) || !Number.isFinite(y) || paper.width <= 0 || paper.height <= 0)
            return null
        return Qt.point(Math.max(0, Math.min(1, x / paper.width)), Math.max(0, Math.min(1, y / paper.height)))
    }

    padding: 1
    implicitWidth: 440
    implicitHeight: 170
    background: ERectangle {
        radius: 6
        border.width: 1
        color: control.backgroundColor
    }
    contentItem: Canvas {
        id: paper

        property var strokes: []
        property string pending: ""
        property var activeStroke: null

        function saveStroke() {
            if (!pending)
                return
            const path = pending
            pending = ""
            control.exported(save(path), path)
        }

        function paintStroke(ctx, stroke) {
            const points = stroke.points
            ctx.fillStyle = stroke.color
            ctx.strokeStyle = stroke.color
            ctx.lineWidth = stroke.size
            ctx.beginPath()
            if (points.length === 1) {
                ctx.arc(points[0].x * width, points[0].y * height, stroke.size / 2, 0, Math.PI * 2)
                ctx.fill()
            } else {
                ctx.moveTo(points[0].x * width, points[0].y * height)
                for (let i = 1; i < points.length; ++i)
                    ctx.lineTo(points[i].x * width, points[i].y * height)
                ctx.stroke()
            }
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onStrokesChanged: requestPaint()
        onActiveStrokeChanged: requestPaint()
        onPainted: {
            if (!pending)
                return
            Qt.callLater(saveStroke)
        }
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            for (const stroke of strokes)
                paintStroke(ctx, stroke)
            if (activeStroke)
                paintStroke(ctx, activeStroke)
        }

        MouseArea {
            anchors.fill: parent
            preventStealing: true
            cursorShape: Qt.CrossCursor

            onReleased: control.endStroke()
            onCanceled: paper.activeStroke = null
            onPressed: function(mouse) { control.beginStroke(mouse.x, mouse.y) }
            onPositionChanged: function(mouse) {
                if (pressed)
                    control.addPoint(mouse.x, mouse.y)
            }
        }
    }
}
