import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property var tasks: []
    property int dayCount: 21
    property int dayWidth: 36
    property var collapsed: []
    property int rowHeight: 38
    property bool editable: true
    property int labelWidth: 170
    property date startDate: new Date()

    readonly property var rows: visibleTasks()
    readonly property int step: Math.max(16, dayWidth)
    readonly property int stride: Math.max(24, rowHeight)
    readonly property int days: Math.max(1, Math.min(3660, dayCount))

    signal taskChanged(var task)
    signal scheduleRejected(var id)

    function end(task) {
        return task.start + (task.milestone ? 0 : task.duration)
    }

    function dependencies(task) {
        return Array.isArray(task.dependsOn) ? task.dependsOn : []
    }

    function dayAt(offset) {
        const date = new Date(startDate)
        date.setDate(date.getDate() + offset)
        return date
    }

    function toggle(id) {
        if (!Array.isArray(collapsed))
            return
        collapsed = collapsed.indexOf(id) >= 0 ? collapsed.filter(function(item) { return item !== id })
            : collapsed.concat([id])
    }

    function visibleTasks() {
        const list = Array.isArray(tasks) ? tasks.filter(function(t) {
            return t && t.id !== undefined && Number.isInteger(t.start) && t.start >= 0
                && (t.milestone || Number.isInteger(t.duration) && t.duration > 0)
        }) : []
        const result = []
        const children = new Map()
        for (const item of list) {
            const parent = item.parentId === undefined ? null : item.parentId
            if (!children.has(parent))
                children.set(parent, [])
            children.get(parent).push(item)
        }
        const seen = new Set()
        function append(parent, depth) {
            if (!children.has(parent) || depth > 100)
                return
            for (const task of children.get(parent)) {
                if (seen.has(task.id))
                    continue
                seen.add(task.id)
                result.push({task: task, level: depth, branch: children.has(task.id)})
                if (!Array.isArray(control.collapsed) || control.collapsed.indexOf(task.id) < 0)
                    append(task.id, depth + 1)
            }
        }
        append(null, 0)
        return result
    }

    function schedule(id, start, duration) {
        if (!enabled || !editable || !Array.isArray(tasks) || !Number.isInteger(start) || start < 0)
            return false
        const index = tasks.findIndex(function(t) { return t && t.id === id })
        if (index < 0 || tasks[index].locked)
            return false
        const next = tasks.slice()
        const item = Object.assign({}, next[index], {start: start, duration: next[index].milestone ? 0 : duration})
        if (!Number.isInteger(item.duration) || (!item.milestone && item.duration < 1) || end(item) > days)
            return false
        next[index] = item
        const valid = next.every(function(task) {
            if (!task)
                return false
            return dependencies(task).every(function(source) {
                if (task.id !== id && source !== id)
                    return true
                const before = next.find(function(entry) { return entry && entry.id === source })
                return before && before.id !== task.id && control.end(before) <= task.start
            })
        })
        if (!valid) {
            scheduleRejected(id)
            return false
        }
        tasks = next
        taskChanged(item)
        return true
    }

    implicitWidth: 680
    implicitHeight: Math.min(340, (rows.length + 1) * stride)

    Flickable {
        id: chart

        clip: true
        anchors.fill: parent
        ScrollBar.vertical: ScrollBar {}
        ScrollBar.horizontal: ScrollBar {}
        boundsBehavior: Flickable.StopAtBounds
        contentHeight: (control.rows.length + 1) * control.stride
        contentWidth: control.labelWidth + control.step * control.days

        Canvas {
            readonly property var inputs: [control.rows, control.step, control.stride, control.labelWidth,
                ETheme.dark, chart.contentX, chart.contentY, width, height]

            x: chart.contentX
            y: chart.contentY
            width: chart.width
            height: chart.height

            onInputsChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.save()
                ctx.translate(-x, -y)
                const step = control.step
                const stride = control.stride
                const start = control.labelWidth
                ctx.strokeStyle = EPaletteManager.ThemePalette.borderDefault(ETheme.dark)
                ctx.lineWidth = 1
                ctx.beginPath()
                for (let d = 0; d <= control.days; ++d) {
                    ctx.moveTo(start + d * step, y)
                    ctx.lineTo(start + d * step, y + height)
                }
                for (let i = 0; i <= control.rows.length + 1; ++i) {
                    ctx.moveTo(x, i * stride)
                    ctx.lineTo(x + width, i * stride)
                }
                ctx.stroke()
                ctx.strokeStyle = EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
                ctx.lineWidth = 1.5
                const positions = new Map()
                control.rows.forEach(function(row, i) { positions.set(row.task.id, i) })
                control.rows.forEach(function(row, i) {
                    for (const id of control.dependencies(row.task)) {
                        if (!positions.has(id))
                            continue
                        const j = positions.get(id)
                        const a = start + step * control.end(control.rows[j].task)
                        const b = start + step * row.task.start
                        const ay = (j + 1.5) * stride
                        const by = (i + 1.5) * stride
                        ctx.beginPath()
                        ctx.moveTo(a - 3, ay)
                        ctx.lineTo(a + 6, ay)
                        ctx.lineTo(a + 6, by - stride / 2)
                        ctx.lineTo(b - 10, by - stride / 2)
                        ctx.lineTo(b - 10, by)
                        ctx.lineTo(b, by)
                        ctx.moveTo(b - 5, by - 4)
                        ctx.lineTo(b, by)
                        ctx.lineTo(b - 5, by + 4)
                        ctx.stroke()
                    }
                })
                ctx.restore()
            }
        }
        Repeater {
            model: control.rows.length

            Item {
                id: line

                readonly property var task: entry.task
                readonly property int duration: task.milestone ? 0 : task.duration || 1
                readonly property var entry: control.rows[index] || ({task: {}, level: 0})

                x: control.labelWidth
                height: control.stride
                y: (index + 1) * control.stride
                width: control.step * control.days

                Rectangle {
                    id: bar

                    radius: line.task.milestone ? 2 : 5
                    opacity: line.task.locked ? 0.55 : 1
                    rotation: line.task.milestone ? 45 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    height: line.task.milestone ? 14 : line.height * 0.58
                    x: ((line.task.start || 0) + drag.offset) * control.step + (line.task.milestone ? -7 : 2)
                    width: line.task.milestone ? 14 : Math.max(10, (line.duration + resize.delta) * control.step - 4)
                    color: line.task.color || EPaletteManager.ThemePalette.fetchColorForStyle(
                        line.task.milestone ? EStyle.Warning : EStyle.Primary)

                    Rectangle {
                        opacity: 0.24
                        color: "white"
                        height: parent.height
                        radius: parent.radius
                        visible: !line.task.milestone
                        width: parent.width * Math.min(1, Math.max(0, Number(line.task.progress) || 0))
                    }
                    MouseArea {
                        id: drag

                        property int offset: 0
                        property real initial: 0

                        anchors.fill: parent
                        preventStealing: true
                        cursorShape: Qt.SizeHorCursor
                        enabled: control.editable && !line.task.locked

                        onCanceled: offset = 0
                        onPressed: function(mouse) { initial = mapToItem(line, mouse.x, mouse.y).x }
                        onReleased: {
                            if (offset)
                                control.schedule(line.task.id, line.task.start + offset, line.duration)
                            offset = 0
                        }
                        onPositionChanged: function(mouse) {
                            if (pressed)
                                offset = Math.round((mapToItem(line, mouse.x, mouse.y).x - initial) / control.step)
                        }
                    }
                    MouseArea {
                        id: resize

                        property int delta: 0
                        property real initial: 0

                        width: 8
                        height: parent.height
                        preventStealing: true
                        anchors.right: parent.right
                        cursorShape: Qt.SizeHorCursor
                        enabled: drag.enabled && !line.task.milestone

                        onCanceled: delta = 0
                        onPressed: function(mouse) { initial = mapToItem(line, mouse.x, mouse.y).x }
                        onReleased: {
                            if (delta)
                                control.schedule(line.task.id, line.task.start, line.duration + delta)
                            delta = 0
                        }
                        onPositionChanged: function(mouse) {
                            if (pressed)
                                delta = Math.round((mapToItem(line, mouse.x, mouse.y).x - initial) / control.step)
                        }

                        Rectangle {
                            width: 2
                            radius: 1
                            color: "#aaeeffff"
                            visible: resize.enabled
                            anchors.centerIn: parent
                            height: parent.height * 0.55
                        }
                    }
                }
            }
        }
        Row {
            z: 2
            y: chart.contentY
            x: control.labelWidth

            Repeater {
                model: control.days

                ERectangle {
                    radius: 0
                    border.width: 1
                    width: control.step
                    height: control.stride

                    EText {
                        font.pixelSize: 11
                        anchors.centerIn: parent
                        text: Qt.formatDate(control.dayAt(index), control.step >= 38 ? "MM/dd" : "dd")
                    }
                }
            }
        }
        Column {
            z: 3
            x: chart.contentX
            y: control.stride

            Repeater {
                model: control.rows

                ERectangle {
                    radius: 0
                    border.width: 1
                    height: control.stride
                    width: control.labelWidth

                    EText {
                        width: parent.width
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        font.bold: modelData.branch
                        leftPadding: 8 + modelData.level * 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: (modelData.branch ? control.collapsed.indexOf(modelData.task.id) >= 0 ? "▸ " : "▾ " : "")
                            + String(modelData.task.label || modelData.task.id)
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: modelData.branch
                        cursorShape: Qt.PointingHandCursor

                        onClicked: control.toggle(modelData.task.id)
                    }
                }
            }
        }
        ERectangle {
            z: 4
            radius: 0
            border.width: 1
            x: chart.contentX
            y: chart.contentY
            height: control.stride
            width: control.labelWidth

            EText {
                font.bold: true
                anchors.centerIn: parent
                text: Qt.formatDate(control.startDate, "yyyy-MM")
            }
        }
    }
}
