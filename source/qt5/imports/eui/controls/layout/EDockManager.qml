import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control
    default property alias content: work.data

    property var panels: []
    property real sideWidth: 190
    property real bottomHeight: 140
    property Component panelDelegate: null

    readonly property alias workspace: work
    readonly property alias floatingArea: windows
    readonly property var floating: inArea("floating")
    readonly property var areas: ["left", "right", "bottom", "floating"]

    signal layoutEdited()
    signal docked(var id, string area)

    function floatPanel(id, x, y) {
        if (!Number.isFinite(x) || !Number.isFinite(y))
            return false
        return dock(id, "floating", {x: x, y: y})
    }

    function inArea(area) {
        return !Array.isArray(panels) ? [] : panels.filter(function(panel) {
            return panel && (panel.area || "left") === area
        })
    }

    function saveLayout() {
        return JSON.stringify(panels.map(function(p) {
            return {id: p.id, area: p.area || "left", x: p.x, y: p.y, width: p.width, height: p.height,
                active: !!p.active}
        }))
    }

    function areaAt(x, y) {
        if (x <= Math.max(36, leftDock.width))
            return "left"
        if (x >= width - Math.max(36, rightDock.width))
            return "right"
        if (y >= height - Math.max(36, bottomDock.height))
            return "bottom"
        return "floating"
    }

    function dock(id, area, position) {
        if (!enabled || areas.indexOf(area) < 0 || !Array.isArray(panels)
            || !panels.some(function(p) { return p && p.id === id }))
            return false
        panels = panels.map(function(p) {
            if (p.id === id)
                return Object.assign({}, p, position || {}, {id: id, area: area, active: true})
            return (p.area || "left") === area ? Object.assign({}, p, {active: false}) : p
        })
        docked(id, area)
        layoutEdited()
        return true
    }

    function restoreLayout(value) {
        let data
        try {
            data = typeof value === "string" ? JSON.parse(value) : value
        } catch (error) {
            return false
        }
        if (!Array.isArray(data) || !Array.isArray(panels) || data.length !== panels.length)
            return false
        const ids = []
        const next = []
        for (const item of data) {
            if (!item || areas.indexOf(item.area) < 0 || ids.indexOf(item.id) >= 0)
                return false
            const match = panels.find(function(p) { return p && p.id === item.id })
            if (!match)
                return false
            const result = Object.assign({}, match, {area: item.area, active: !!item.active})
            for (const key of ["x", "y", "width", "height"]) {
                if (item[key] === undefined) {
                    delete result[key]
                    continue
                }
                if (!Number.isFinite(item[key]) || ((key === "width" || key === "height") && item[key] <= 0))
                    return false
                result[key] = item[key]
            }
            ids.push(item.id)
            next.push(result)
        }
        panels = next
        layoutEdited()
        return true
    }

    implicitWidth: 760
    implicitHeight: 380

    onFloatingChanged: if (windows)
        windows.documents = floating

    Item {
        id: work

        clip: true
        x: leftDock.width
        height: Math.max(0, control.height - bottomDock.height)
        width: Math.max(0, control.width - x - rightDock.width)
    }
    Loader {
        id: leftDock

        property string area: "left"

        readonly property var tabs: control.inArea(area)

        height: control.height
        sourceComponent: group
        active: tabs.length > 0
        width: active ? Math.min(Math.max(0, control.sideWidth), control.width * 0.4) : 0
    }
    Loader {
        id: rightDock

        property string area: "right"

        readonly property var tabs: control.inArea(area)

        height: control.height
        sourceComponent: group
        active: tabs.length > 0
        anchors.right: parent.right
        width: active ? Math.min(Math.max(0, control.sideWidth), control.width * 0.4) : 0
    }
    Loader {
        id: bottomDock

        property string area: "bottom"

        readonly property var tabs: control.inArea(area)

        x: work.x
        width: work.width
        sourceComponent: group
        active: tabs.length > 0
        anchors.bottom: parent.bottom
        height: active ? Math.min(Math.max(0, control.bottomHeight), control.height * 0.48) : 0
    }
    Component {
        id: group

        ERectangle {
            id: groupBox

            readonly property var current: tabs.find(function(p) { return p.active }) || tabs[0] || ({})

            radius: 6
            clip: true
            border.width: 1

            Flickable {
                x: 6
                y: 6
                clip: true
                height: 34
                contentWidth: headers.implicitWidth
                width: Math.max(0, parent.width - 12)
                boundsBehavior: Flickable.StopAtBounds

                Row {
                    id: headers

                    spacing: 4

                    Repeater {
                        model: tabs

                        ERectangle {
                            radius: 4
                            height: 28
                            width: Math.max(62, title.implicitWidth + 18)
                            color: modelData.id === groupBox.current.id
                                ? EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary) : "transparent"

                            EText {
                                id: title

                                anchors.centerIn: parent
                                textFormat: Text.PlainText
                                text: String(modelData.title || modelData.id)
                                color: modelData.id === groupBox.current.id ? "white"
                                    : EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
                            }
                            MouseArea {
                                property point origin

                                anchors.fill: parent
                                preventStealing: true
                                cursorShape: Qt.OpenHandCursor

                                onPressed: function(mouse) { origin = mapToItem(control, mouse.x, mouse.y) }
                                onReleased: function(mouse) {
                                    const pt = mapToItem(control, mouse.x, mouse.y)
                                    const delta = Math.abs(pt.x - origin.x) + Math.abs(pt.y - origin.y)
                                    const destination = delta < 6 ? area : control.areaAt(pt.x, pt.y)
                                    if (destination === "floating")
                                        control.floatPanel(modelData.id, pt.x - 60, pt.y - 15)
                                    else
                                        control.dock(modelData.id, destination)
                                }
                            }
                        }
                    }
                }
            }
            Loader {
                property var document: groupBox.current

                anchors.margins: 10
                anchors.fill: parent
                anchors.topMargin: 42
                sourceComponent: control.panelDelegate || label
            }
        }
    }
    Component {
        id: label

        EText {
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: String(document.text || "")
        }
    }
    EMdiArea {
        id: windows

        closable: false
        anchors.fill: parent
        documentDelegate: control.panelDelegate

        Component.onCompleted: documents = control.floating
        onMoved: function(id, rect) {
            control.dock(id, "floating", {x: rect.x, y: rect.y})
        }
        onResized: function(id, rect) {
            control.dock(id, "floating", {width: rect.width, height: rect.height})
        }
        onDropped: function(id, x, y) {
            const area = control.areaAt(x, y)
            if (area !== "floating")
                control.dock(id, area)
        }
    }
}
