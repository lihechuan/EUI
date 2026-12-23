import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: control

    property real zoom: 2
    property var layers: []
    property var markers: []
    property real latitude: 0
    property real longitude: 0
    property var hiddenLayers: []
    property bool showControls: true
    property Component markerDelegate: null

    readonly property point center: project(longitude, latitude)
    readonly property real worldSize: 256 * Math.pow(2, isFinite(zoom) ? Math.max(0, Math.min(22, zoom)) : 0)
    readonly property var visibleLayers: Array.isArray(layers) ? layers.filter(function(layer) {
        return layer && (layer.visible !== false || geography.revealed.indexOf(layer.id) >= 0)
            && (!Array.isArray(hiddenLayers) || hiddenLayers.indexOf(layer.id) < 0)
    }) : []
    readonly property var visibleMarkers: {
        const points = []
        for (const item of geography.shapes) {
            const shape = item.geometry
            if (shape.type !== "Point" && shape.type !== "MultiPoint")
                continue
            const coordinates = shape.type === "Point" ? [shape.coordinates] : shape.coordinates
            const props = item.properties
            for (const c of coordinates) {
                if (Array.isArray(c) && validCoordinate(c[0], c[1]))
                    points.push({longitude: c[0], latitude: c[1], layer: item.layer.id, properties: props,
                        label: props.label || props.name || "", color: props.color || item.layer.color || item.layer.stroke})
            }
        }
        if (Array.isArray(markers)) {
            for (const marker of markers) {
                if (marker && validCoordinate(marker.longitude, marker.latitude) && layerVisible(marker.layer))
                    points.push(marker)
            }
        }
        return points
    }

    signal markerClicked(var marker)
    signal viewChanged(real longitude, real latitude, real zoom)

    function validCoordinate(lon, lat) {
        return Number.isFinite(lon) && Number.isFinite(lat) && Math.abs(lat) <= 90 && Math.abs(lon) <= 180
    }

    function toScreen(lon, lat) {
        const p = project(lon, lat)
        const delta = p.x - center.x
        return Qt.point(width / 2 + delta - Math.round(delta / worldSize) * worldSize,
            height / 2 + p.y - center.y)
    }

    function project(lon, lat) {
        const rad = Math.max(-85.05112878, Math.min(85.05112878, lat)) * Math.PI / 180
        return Qt.point((lon + 180) / 360 * worldSize,
            (1 - Math.log(Math.tan(Math.PI / 4 + rad / 2)) / Math.PI) * worldSize / 2)
    }

    function fromScreen(x, y) {
        const u = (center.x + x - width / 2) / worldSize
        const v = Math.max(0, Math.min(1, (center.y + y - height / 2) / worldSize))
        return Qt.point((u - Math.floor(u)) * 360 - 180,
            Math.atan(Math.sinh(Math.PI * (1 - 2 * v))) * 180 / Math.PI)
    }

    function setView(lon, lat, level) {
        if (!enabled || !validCoordinate(lon, lat) || !Number.isFinite(level) || level < 0 || level > 22)
            return false
        latitude = Math.max(-85.05112878, Math.min(85.05112878, lat))
        longitude = lon
        zoom = level
        viewChanged(longitude, latitude, zoom)
        return true
    }

    function layerVisible(id) {
        if (id === undefined || id === null)
            return true
        if (Array.isArray(hiddenLayers) && hiddenLayers.indexOf(id) >= 0)
            return false
        return !Array.isArray(layers) || geography.revealed.indexOf(id) >= 0
            || !layers.some(function(layer) { return layer && layer.id === id && layer.visible === false })
    }

    function setLayerVisible(id, visible) {
        if (id === null || id === undefined || !Array.isArray(layers)
            || !layers.some(function(layer) { return layer && layer.id === id }))
            return false
        if (visible && geography.revealed.indexOf(id) < 0)
            geography.revealed = geography.revealed.concat([id])
        const hidden = Array.isArray(hiddenLayers) ? hiddenLayers.filter(function(key) { return key !== id }) : []
        if (!visible)
            hidden.push(id)
        hiddenLayers = hidden
        return true
    }

    radius: 6
    clip: true
    implicitWidth: 560
    implicitHeight: 300
    color: ETheme.dark ? "#182735" : "#e4f1fa"

    onLayersChanged: geography.revealed = []

    Canvas {
        id: geography

        property var revealed: []

        readonly property var inputs: [shapes, control.center, control.worldSize, width, height, ETheme.dark]
        readonly property var shapes: {
            const result = []
            function collect(data, layer, properties, depth) {
                if (!data || depth > 32)
                    return
                if (Array.isArray(data.features)) {
                    for (const feature of data.features)
                        collect(feature, layer, null, depth + 1)
                } else if (data.geometry) {
                    collect(data.geometry, layer, data.properties, depth + 1)
                } else if (data.type === "GeometryCollection" && Array.isArray(data.geometries)) {
                    for (const geometry of data.geometries)
                        collect(geometry, layer, properties, depth + 1)
                } else if (Array.isArray(data.coordinates)) {
                    result.push({geometry: data, layer: layer, properties: properties || {}})
                }
            }
            for (const layer of control.visibleLayers)
                collect(layer.data || layer, layer, null, 0)
            return result
        }

        function trace(ctx, points, close) {
            if (!Array.isArray(points))
                return
            let previous = null
            for (const c of points) {
                if (!Array.isArray(c) || !control.validCoordinate(c[0], c[1]))
                    continue
                const p = control.toScreen(c[0], c[1])
                if (previous === null) {
                    ctx.moveTo(p.x, p.y)
                } else {
                    p.x -= Math.round((p.x - previous) / control.worldSize) * control.worldSize
                    ctx.lineTo(p.x, p.y)
                }
                previous = p.x
            }
            if (close && previous !== null)
                ctx.closePath()
        }

        function render(ctx, geometry, layer) {
            if (geometry.type === "Point" || geometry.type === "MultiPoint")
                return
            const polygon = geometry.type === "Polygon" || geometry.type === "MultiPolygon"
            const groups = geometry.type === "Polygon" ? [geometry.coordinates]
                : geometry.type === "MultiPolygon" ? geometry.coordinates
                : geometry.type === "LineString" ? [[geometry.coordinates]]
                : geometry.type === "MultiLineString" ? [geometry.coordinates] : []
            ctx.fillStyle = layer.fill || (ETheme.dark ? "#285248" : "#b4dbcb")
            ctx.strokeStyle = layer.stroke || (ETheme.dark ? "#6ad5bc" : "#32977c")
            ctx.lineWidth = Math.max(1, Number(layer.width) || 2)
            for (const group of groups) {
                if (!Array.isArray(group))
                    continue
                ctx.beginPath()
                for (const points of group)
                    trace(ctx, points, polygon)
                if (polygon)
                    ctx.fill()
                ctx.stroke()
            }
        }

        anchors.fill: parent

        onInputsChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = ETheme.dark ? "#223e51" : "#cee2f0"
            ctx.lineWidth = 1
            ctx.beginPath()
            for (let x = (width / 2 - control.center.x) % 64; x < width; x += 64) {
                ctx.moveTo(x, 0)
                ctx.lineTo(x, height)
            }
            for (let y = (height / 2 - control.center.y) % 64; y < height; y += 64) {
                ctx.moveTo(0, y)
                ctx.lineTo(width, y)
            }
            ctx.stroke()
            for (const shape of shapes)
                render(ctx, shape.geometry, shape.layer)
        }
    }
    MouseArea {
        property point previous

        anchors.fill: parent
        preventStealing: true
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

        onPressed: function(mouse) { previous = Qt.point(mouse.x, mouse.y) }
        onPositionChanged: function(mouse) {
            if (!pressed)
                return
            const next = control.fromScreen(width / 2 + previous.x - mouse.x, height / 2 + previous.y - mouse.y)
            control.setView(next.x, next.y, control.zoom)
            previous = Qt.point(mouse.x, mouse.y)
        }
        onWheel: function(wheel) {
            const next = Math.max(0, Math.min(22, control.zoom + wheel.angleDelta.y / 120))
            if (next === control.zoom)
                return
            const ratio = Math.pow(2, control.zoom - next)
            const center = control.fromScreen(wheel.x + (width / 2 - wheel.x) * ratio,
                wheel.y + (height / 2 - wheel.y) * ratio)
            control.setView(center.x, center.y, next)
        }
    }
    Repeater {
        model: control.visibleMarkers

        Loader {
            property var marker: modelData

            readonly property point pos: control.toScreen(marker.longitude, marker.latitude)

            x: pos.x - width / 2
            y: pos.y - height / 2
            sourceComponent: control.markerDelegate || pin
        }
    }
    Component {
        id: pin

        Rectangle {
            radius: 7
            width: 14
            height: 14
            border.width: 2
            border.color: "white"
            color: marker.color || EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)

            EText {
                y: 18
                font.bold: true
                textFormat: Text.PlainText
                text: String(marker.label || "")
                anchors.horizontalCenter: parent.horizontalCenter
            }
            MouseArea {
                anchors.margins: -6
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                onClicked: control.markerClicked(marker)
            }
        }
    }
    Column {
        x: 10
        y: 10
        spacing: 4
        visible: control.showControls

        Repeater {
            model: ["+", "−"]

            EButton {
                width: 34
                text: modelData

                onClicked: control.setView(control.longitude, control.latitude,
                    Math.max(0, Math.min(22, control.zoom + (index === 0 ? 1 : -1))))
            }
        }
    }
    Column {
        spacing: 4
        anchors.margins: 10
        anchors.top: parent.top
        anchors.right: parent.right
        visible: control.showControls

        Repeater {
            model: Array.isArray(control.layers) ? control.layers : []

            ETag {
                checkable: true
                checked: modelData ? control.layerVisible(modelData.id) : false
                text: modelData ? String(modelData.label || modelData.id || "") : ""

                onChanged: function(checked) { control.setLayerVisible(modelData.id, checked) }
            }
        }
    }
}
