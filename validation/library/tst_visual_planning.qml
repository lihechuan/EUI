import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function chartImage(chart) {
        let image = null
        verify(chart.grabToImage(function(result) { image = result.image }))
        tryVerify(function() { return image !== null })
        return image
    }

    function test_orgChartLabelWidth() {
        const provider = createTemporaryObject(organization, root)
        const chart = provider.chart
        const initial = chartImage(chart)
        provider.size = EStyle.Small
        verify(chartImage(chart) == initial, "A font change must not expose a label with no available width")
        chart.nodeWidth = 200
        const wide = chartImage(chart)
        chart.model = [{key: "root", label: ""}]
        verify(chartImage(chart) != wide, "Widening the node must restore its label")
    }

    function test_gantt() {
        const plan = createTemporaryObject(gantt, root)
        plan.tasks = [{id: 1, start: 0, duration: 8, locked: true},
            {id: 2, parentId: 1, start: 0, duration: 3},
            {id: 3, parentId: 1, start: 4, duration: 3, dependsOn: [2]},
            {id: 4, start: 7, milestone: true, dependsOn: [3]}]
        compare(plan.rows.length, 4)
        verify(!plan.schedule(1, 1, 8))
        verify(!plan.schedule(2, 0, 5))
        verify(!plan.schedule(3, 1, 2))
        verify(!plan.schedule(3, 5, 3))
        verify(plan.schedule(2, 1, 3))
        verify(plan.schedule(4, 8, 9))
        compare(plan.tasks[3].duration, 0)
        plan.toggle(1)
        compare(plan.rows.length, 2)
        plan.toggle(1)
        compare(plan.rows.length, 4)
        wait(20)
    }

    function test_flow() {
        const chart = createTemporaryObject(diagram, root)
        verify(chart.addNode({id: 0, x: 12, y: 60}))
        verify(chart.addNode({id: 1, x: 240, y: 36}))
        verify(!chart.addNode({id: 1, x: 0, y: 0}))
        verify(!chart.connectNodes(0, 0))
        verify(!chart.connectNodes(0, 2))
        verify(chart.connectNodes(0, 1))
        verify(!chart.connectNodes(0, 1))
        verify(chart.moveNode(1, 224, 95))
        compare(chart.nodeFor(1).x, 228)
        compare(chart.nodeFor(1).y, 96)
        compare(chart.selectRect(Qt.rect(0, 0, 150, 100)).length, 1)
        verify(chart.removeSelected())
        compare(chart.edges.length, 0)
        verify(chart.undo())
        compare(chart.edges.length, 1)
        verify(chart.undo())
        compare(chart.nodeFor(1).x, 240)
        wait(20)
        mousePress(chart, 6, 8)
        mouseMove(chart, 390, 110)
        mouseRelease(chart, 390, 110)
        compare(chart.selection.length, 2)
        chart.editable = false
        verify(!chart.removeSelected())
    }

    function test_map() {
        const map = createTemporaryObject(geo, root)
        verify(map.setView(105, 36, 4))
        const pt = map.toScreen(108.8, 35.68)
        const ll = map.fromScreen(pt.x, pt.y)
        verify(Math.abs(ll.x - 108.8) < 0.0001)
        verify(Math.abs(ll.y - 35.68) < 0.0001)
        verify(!map.setView(0, 92, 4))
        verify(!map.setView(NaN, 12, 4))
        map.layers = [{id: "road", type: "LineString", coordinates: [[102, 34], [104, 35], [108.8, 35.68]]}]
        map.markers = [{longitude: 108.8, latitude: 35.68, label: "A", layer: "road"},
            {longitude: 180, latitude: -93}, null]
        compare(map.visibleMarkers.length, 1)
        wait(40)
        verify(map.setLayerVisible("road", false))
        compare(map.visibleLayers.length, 0)
        compare(map.visibleMarkers.length, 0)
        verify(map.setLayerVisible("road", true))
        compare(map.visibleMarkers.length, 1)
        mousePress(map, 120, 130)
        mouseMove(map, 164, 160)
        mouseRelease(map, 164, 160)
        verify(map.longitude < 105)
    }

    function test_mapFeatures() {
        const map = createTemporaryObject(geo, root)
        const point = {type: "Point", coordinates: [0, 0]}
        const group = {type: "GeometryCollection", geometries: [
            {type: "MultiPoint", coordinates: [[-40, 20], [32, -16], ["3", 4], [0, 93], null]},
            {type: "LineString", coordinates: [[-40, 20], [32, -16]]}
        ]}
        map.layers = [{id: "stops", data: {type: "FeatureCollection", features: [
            {type: "Feature", properties: {name: "Hub"}, geometry: point},
            {type: "Feature", properties: {label: "Stop"}, geometry: group},
            {type: "Feature", geometry: null}
        ]}}]
        compare(map.visibleMarkers.length, 3)
        compare(map.visibleMarkers[0].label, "Hub")
        compare(map.visibleMarkers[2].label, "Stop")
        compare(map.visibleMarkers[2].longitude, 32)
        let hit = null
        map.markerClicked.connect(function(marker) { hit = marker })
        wait(30)
        mouseClick(map, map.width / 2, map.height / 2)
        verify(hit !== null)
        compare(hit.layer, "stops")
        compare(hit.properties.name, "Hub")
        verify(map.setLayerVisible("stops", false))
        compare(map.visibleMarkers.length, 0)
        verify(map.setLayerVisible("stops", true))
        compare(map.visibleMarkers.length, 3)
        map.layers = [{id: "quiet", visible: false, geometry: point}]
        map.markers = [{layer: "quiet", longitude: 5, latitude: 8}]
        compare(map.visibleMarkers.length, 0)
        verify(map.setLayerVisible("quiet", true))
        compare(map.visibleMarkers.length, 2)
        verify(!map.setLayerVisible("missing", false))
        map.layers = [{id: "quiet", visible: false, geometry: point}]
        compare(map.visibleMarkers.length, 0)
    }

    width: 800
    height: 600
    visible: true
    when: windowShown
    name: "VisualPlanning"

    Component {
        id: organization

        EConfigProvider {
            property alias chart: graph

            width: 480
            height: 100
            size: EStyle.Medium

            EOrgChart {
                id: graph

                nodeWidth: 22
                anchors.fill: parent
                model: [{key: "root", label: "A long organization name that cannot fit"}]
            }
        }
    }
    Component {
        id: geo

        EMapView {}
    }
    Component {
        id: diagram

        EDiagram {}
    }
    Component {
        id: gantt

        EGantt {}
    }
}
