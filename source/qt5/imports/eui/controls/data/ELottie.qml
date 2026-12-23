import EUI 1.0
import QtQuick 2.15

Item {
    id: control

    property int loops: -1
    property real speed: 1
    property url source: ""
    property bool autoPlay: true
    property var animationData: null

    readonly property alias playing: clock.running
    readonly property alias errorString: clock.error
    readonly property alias progress: clock.progress
    readonly property bool ready: clock.document !== null && !errorString
    readonly property real duration: ready ? (clock.document.op - clock.document.ip) * 1000 / clock.document.fr : 0
    readonly property real frame: ready ? clock.document.ip + Math.min(1 - 1e-9, progress)
        * (clock.document.op - clock.document.ip) : 0

    signal finished()
    signal failed(string message)

    function pause() {
        clock.stop()
    }

    function stop() {
        pause()
        clock.cycle = 0
        clock.progress = 0
    }

    function reject(reason) {
        stop()
        clock.document = null
        clock.error = reason
        failed(reason)
        surface.requestPaint()
        return false
    }

    function seek(ratio) {
        if (!ready || !Number.isFinite(ratio) || ratio < 0 || ratio > 1)
            return false
        clock.last = Date.now()
        clock.progress = ratio
        return true
    }

    function play() {
        if (!enabled || !ready || !isFinite(speed) || speed <= 0 || loops === 0)
            return false
        if (progress >= 1)
            stop()
        clock.last = Date.now()
        clock.start()
        return true
    }

    function validateShapes(items, depth) {
        if (!Array.isArray(items) || depth > 24)
            return false
        return items.every(function(shape) {
            if (!shape || ["gr", "tr", "rc", "el", "sh", "fl", "st"].indexOf(shape.ty) < 0)
                return false
            if (shape.ty === "gr")
                return control.validateShapes(shape.it, depth + 1)
            if (shape.ty === "sh")
                return clock.validPath(shape.ks)
            return true
        })
    }

    function sample(property, time, fallback) {
        if (!property || property.k === undefined)
            return fallback
        const keys = property.k
        if (!Array.isArray(keys) || !keys.length || !keys[0] || keys[0].t === undefined)
            return keys
        let n = 0
        while (n + 1 < keys.length && time >= keys[n + 1].t)
            ++n
        const a = keys[n]
        const b = keys[n + 1]
        const start = a.s !== undefined ? a.s : n ? keys[n - 1].e || keys[n - 1].s : fallback
        if (!b || time <= a.t || a.h || b.t <= a.t)
            return start
        const end = b.s === undefined ? a.e : b.s
        if (end === undefined)
            return start
        const t = (time - a.t) / (b.t - a.t)
        const values = Array.isArray(start) ? start : [start]
        return values.map(function(value, dim) {
            function coord(p) {
                return Number(Array.isArray(p) ? p[Math.min(dim, p.length - 1)] : p)
            }
            function cubic(u, first, second) {
                return 3 * u * (1 - u) * ((1 - u) * coord(first) + u * coord(second)) + u * u * u
            }
            let ratio = t
            if (a.o && a.i) {
                let low = 0
                let high = 1
                for (let i = 0; i < 12; ++i) {
                    const mid = (low + high) / 2
                    if (cubic(mid, a.o.x, a.i.x) < t)
                        low = mid
                    else
                        high = mid
                }
                ratio = cubic((low + high) / 2, a.o.y, a.i.y)
            }
            return value + (coord(end) - value) * ratio
        })
    }

    function reload() {
        stop()
        clock.error = ""
        clock.document = null
        clock.parents = []
        surface.requestPaint()
        let data = animationData
        if (source.toString().length) {
            const result = ETableIO.readText(source)
            if (!result.ok)
                return reject(result.message)
            data = result.text
        }
        if (data === null || data === "")
            return false
        try {
            if (typeof data === "string")
                data = JSON.parse(data)
        } catch (error) {
            return reject(String(error.message))
        }
        if (!data || !Array.isArray(data.layers) || !data.layers.length || !Number.isFinite(data.fr)
            || !Number.isFinite(data.ip) || !Number.isFinite(data.op) || data.op <= data.ip || data.fr <= 0
            || !Number.isFinite(data.w) || !Number.isFinite(data.h) || data.w <= 0 || data.h <= 0)
            return reject(ELocale.texts.LottieInvalid)
        const durationMs = (data.op - data.ip) * 1000 / data.fr
        if (!Number.isFinite(durationMs) || durationMs <= 0)
            return reject(ELocale.texts.LottieInvalid)
        const byId = Object.create(null)
        for (const layer of data.layers) {
            if (!layer || ![1, 3, 4].includes(layer.ty) || layer.tt || layer.ddd || layer.ef && layer.ef.length
                || !clock.validMask(layer) || (layer.ty === 4 && !validateShapes(layer.shapes, 0)))
                return reject(ELocale.texts.LottieUnsupported)
            if (layer.ind !== undefined) {
                if (!Number.isInteger(layer.ind) || byId[layer.ind])
                    return reject(ELocale.texts.LottieInvalid)
                byId[layer.ind] = layer
            }
        }
        const parents = []
        for (const layer of data.layers) {
            const chain = []
            let link = layer
            while (link.parent !== undefined) {
                if (!Number.isInteger(link.parent) || !byId[link.parent] || chain.length >= 32)
                    return reject(ELocale.texts.LottieInvalid)
                link = byId[link.parent]
                if (link === layer || chain.includes(link))
                    return reject(ELocale.texts.LottieInvalid)
                chain.push(link)
            }
            parents.push(chain.reverse())
        }
        clock.parents = parents
        clock.document = data
        surface.requestPaint()
        if (autoPlay)
            play()
        return true
    }

    implicitWidth: 220
    implicitHeight: 160

    onEnabledChanged: if (!enabled)
        pause()
    onFrameChanged: surface.requestPaint()
    onSourceChanged: if (clock && clock.loaded)
        reload()
    Component.onCompleted: {
        clock.loaded = true
        reload()
    }
    onAnimationDataChanged: if (clock && clock.loaded)
        reload()

    Timer {
        id: clock

        property int cycle: 0
        property real last: 0
        property var parents: []
        property string error: ""
        property real progress: 0
        property var document: null
        property bool loaded: false

        function validPath(property) {
            const path = property && property.k
            if (!path || property.a || !Array.isArray(path.v))
                return false
            function points(values) {
                return Array.isArray(values) && values.every(function(point) {
                    return Array.isArray(point) && Number.isFinite(point[0]) && Number.isFinite(point[1])
                })
            }
            return points(path.v) && (path.i === undefined || points(path.i))
                && (path.o === undefined || points(path.o))
        }

        function validMask(layer) {
            const masks = layer.masksProperties
            if (masks === undefined || (Array.isArray(masks) && !masks.length))
                return !layer.hasMask
            if (!Array.isArray(masks) || masks.length !== 1 || !masks[0])
                return false
            const mask = masks[0]
            return mask.mode === "a" && !mask.inv && (!mask.o || mask.o.k === 100)
                && (!mask.x || mask.x.k === 0) && validPath(mask.pt)
                && mask.pt.k.c === true && mask.pt.k.v.length >= 3
        }

        interval: 16
        repeat: true

        onTriggered: {
            const now = Date.now()
            if (!control.ready || control.loops === 0 || control.speed <= 0 || !isFinite(control.speed)) {
                control.pause()
                return
            }
            const next = progress + Math.max(0, now - last) * control.speed / control.duration
            last = now
            cycle += Math.floor(next)
            if (control.loops > 0 && cycle >= control.loops) {
                progress = 1
                control.pause()
                control.finished()
            } else {
                progress = next % 1
            }
        }
    }
    Canvas {
        id: surface

        function styleColor(style, time) {
            const color = control.sample(style.c, time, [0, 0, 0])
            return Qt.rgba(color[0], color[1], color[2], Number(control.sample(style.o, time, 100)) / 100)
        }

        function drawPath(ctx, path) {
            const vertices = path.v
            if (!vertices.length)
                return
            ctx.moveTo(vertices[0][0], vertices[0][1])
            for (let i = 1; i < vertices.length + (path.c ? 1 : 0); ++i) {
                const j = i % vertices.length
                const a = vertices[i - 1]
                const b = vertices[j]
                const out = path.o && path.o[i - 1] || [0, 0]
                const into = path.i && path.i[j] || [0, 0]
                ctx.bezierCurveTo(a[0] + out[0], a[1] + out[1], b[0] + into[0], b[1] + into[1], b[0], b[1])
            }
            if (path.c)
                ctx.closePath()
        }

        function applyTransform(ctx, properties, time, parentLayer) {
            if (!properties)
                return
            const p = control.sample(properties.p, time, [0, 0])
            const a = control.sample(properties.a, time, [0, 0])
            const s = control.sample(properties.s, time, [100, 100])
            const r = Number(control.sample(properties.r, time, 0))
            ctx.translate(p[0], p[1])
            ctx.rotate(r * Math.PI / 180)
            ctx.scale(s[0] / 100, s[1] / 100)
            ctx.translate(-a[0], -a[1])
            if (!parentLayer)
                ctx.globalAlpha *= Number(control.sample(properties.o, time, 100)) / 100
        }

        function drawGroup(ctx, items, time, fill, stroke) {
            ctx.save()
            for (let i = items.length - 1; i >= 0; --i) {
                const item = items[i]
                if (item.hd)
                    continue
                if (item.ty === "tr")
                    applyTransform(ctx, item, time)
                else if (item.ty === "fl")
                    fill = item
                else if (item.ty === "st")
                    stroke = item
                else if (item.ty === "gr")
                    drawGroup(ctx, item.it, time, fill, stroke)
                else {
                    const p = control.sample(item.p, time, [0, 0])
                    const s = control.sample(item.s, time, [0, 0])
                    const x = p[0] - s[0] / 2
                    const y = p[1] - s[1] / 2
                    ctx.beginPath()
                    if (item.ty === "el")
                        ctx.ellipse(x, y, s[0], s[1])
                    else if (item.ty === "rc") {
                        const radius = Number(control.sample(item.r, time, 0))
                        ctx.roundedRect(x, y, s[0], s[1], radius, radius)
                    } else {
                        drawPath(ctx, item.ks.k)
                    }
                    if (fill) {
                        ctx.fillStyle = styleColor(fill, time)
                        ctx.fill()
                    }
                    if (stroke) {
                        ctx.lineWidth = Number(control.sample(stroke.w, time, 1))
                        ctx.strokeStyle = styleColor(stroke, time)
                        ctx.stroke()
                    }
                }
            }
            ctx.restore()
        }

        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.clearRect(0, 0, width, height)
            if (!control.ready)
                return
            const data = clock.document
            const scale = Math.min(width / data.w, height / data.h)
            ctx.translate((width - data.w * scale) / 2, (height - data.h * scale) / 2)
            ctx.scale(scale, scale)
            ctx.beginPath()
            ctx.rect(0, 0, data.w, data.h)
            ctx.clip()
            try {
                for (let i = data.layers.length - 1; i >= 0; --i) {
                    const layer = data.layers[i]
                    if (layer.ty === 3 || layer.hd || control.frame < layer.ip || control.frame >= layer.op)
                        continue
                    ctx.save()
                    for (const ancestor of clock.parents[i])
                        applyTransform(ctx, ancestor.ks, control.frame, true)
                    applyTransform(ctx, layer.ks, control.frame)
                    if (layer.masksProperties && layer.masksProperties.length) {
                        ctx.beginPath()
                        drawPath(ctx, layer.masksProperties[0].pt.k)
                        ctx.clip()
                    }
                    if (layer.ty === 1) {
                        ctx.fillStyle = layer.sc
                        ctx.fillRect(0, 0, layer.sw, layer.sh)
                    } else {
                        drawGroup(ctx, layer.shapes, control.frame, null, null)
                    }
                    ctx.restore()
                }
            } catch (e) {
                control.reject(ELocale.texts.LottieInvalid)
            }
        }
    }
    EText {
        type: "danger"
        width: parent.width
        wrapMode: Text.Wrap
        anchors.centerIn: parent
        visible: text.length > 0
        text: control.errorString
    }
}
