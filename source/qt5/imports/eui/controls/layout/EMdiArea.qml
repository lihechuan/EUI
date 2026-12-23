import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property var documents: []
    property var activeId: null
    property bool closable: true
    property int minimumHeight: 86
    property int minimumWidth: 128
    property Component documentDelegate: null

    readonly property int count: Array.isArray(documents) ? documents.length : 0

    signal closed(var id)
    signal activated(var id)
    signal moved(var id, rect geometry)
    signal resized(var id, rect geometry)
    signal dropped(var id, real x, real y)

    function activate(id) {
        if (!enabled || indexOf(id) < 0)
            return false
        activeId = id
        activated(id)
        return true
    }

    function indexOf(id) {
        return Array.isArray(documents)
            ? documents.findIndex(function(item) { return item && item.id === id }) : -1
    }

    function add(document) {
        if (!enabled || !document || document.id === undefined || document.id === null
            || indexOf(document.id) >= 0 || !Array.isArray(documents))
            return false
        documents = documents.concat([Object.assign({}, document)])
        return activate(document.id)
    }

    function close(id) {
        const index = indexOf(id)
        if (!enabled || !closable || index < 0 || documents[index].closable === false)
            return false
        const next = documents.slice()
        next.splice(index, 1)
        documents = next
        if (activeId === id)
            activeId = count ? documents[Math.min(index, count - 1)].id : null
        closed(id)
        return true
    }

    function setGeometry(id, rect) {
        const i = indexOf(id)
        if (!enabled || i < 0 || !rect || ![rect.x, rect.y, rect.width, rect.height].every(Number.isFinite)
            || rect.width <= 0 || rect.height <= 0)
            return false
        const next = documents.slice()
        next[i] = Object.assign({}, next[i], {x: rect.x, y: rect.y, width: rect.width, height: rect.height})
        documents = next
        return true
    }

    function geometry(index) {
        const item = documents[index] || ({})
        const offset = index % 8 * 24
        const w = Math.min(width, Math.max(Math.max(1, minimumWidth), Number(item.width) || width * 0.56))
        const h = Math.min(height, Math.max(Math.max(1, minimumHeight), Number(item.height) || height * 0.62))
        const x = Number.isFinite(item.x) ? item.x : offset
        const y = Number.isFinite(item.y) ? item.y : offset
        return Qt.rect(Math.max(0, Math.min(width - w, x)), Math.max(0, Math.min(height - h, y)), w, h)
    }

    function arrange(mode) {
        if (!enabled || !count || ["cascade", "tile", "vertical", "horizontal"].indexOf(mode) < 0)
            return false
        const cols = mode === "horizontal" ? count : mode === "vertical" ? 1 : Math.ceil(Math.sqrt(count))
        const rows = Math.ceil(count / cols)
        const w = width / cols
        const h = height / rows
        if (mode !== "cascade" && (w < minimumWidth || h < minimumHeight))
            return false
        documents = documents.map(function(item, i) {
            const offset = i % 8 * 24
            const rect = mode === "cascade"
                ? {x: offset, y: offset, width: width * 0.56, height: height * 0.62}
                : {x: i % cols * w, y: Math.floor(i / cols) * h, width: w, height: h}
            return Object.assign({}, item, rect)
        })
        return true
    }

    clip: true
    implicitWidth: 640
    implicitHeight: 320

    Repeater {
        model: control.count

        ERectangle {
            id: box

            readonly property rect frame: control.geometry(index)
            readonly property bool current: control.activeId === document.id
            readonly property var document: control.documents[index] || ({})

            radius: 6
            clip: true
            border.width: 1
            x: frame.x + titleBar.dx
            y: frame.y + titleBar.dy
            width: frame.width + handle.dx
            height: frame.height + handle.dy
            z: current ? control.count + 1 : index
            border.color: current ? EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                : EPaletteManager.ThemePalette.borderDefault(ETheme.dark)

            TapHandler {
                onPressedChanged: if (pressed)
                    control.activate(box.document.id)
            }
            Rectangle {
                x: 1
                y: 1
                height: 32
                opacity: 0.14
                color: box.border.color
                width: parent.width - 2
            }
            EText {
                y: 7
                x: 10
                elide: Text.ElideRight
                font.bold: box.current
                textFormat: Text.PlainText
                width: Math.max(0, box.width - 52)
                text: String(box.document.title || box.document.id)
            }
            MouseArea {
                id: titleBar

                property real dx: 0
                property real dy: 0
                property point start

                height: 32
                preventStealing: true
                cursorShape: Qt.SizeAllCursor
                width: parent.width - (closeButton.visible ? 34 : 0)

                onCanceled: {
                    dx = 0
                    dy = 0
                }
                onPressed: function(mouse) {
                    control.activate(box.document.id)
                    start = mapToItem(control, mouse.x, mouse.y)
                }
                onPositionChanged: function(mouse) {
                    if (!pressed)
                        return
                    const p = mapToItem(control, mouse.x, mouse.y)
                    dx = Math.max(-box.frame.x, Math.min(control.width - box.frame.width - box.frame.x, p.x - start.x))
                    dy = Math.max(-box.frame.y, Math.min(control.height - box.frame.height - box.frame.y, p.y - start.y))
                }
                onReleased: function(mouse) {
                    const pt = mapToItem(control, mouse.x, mouse.y)
                    const id = box.document.id
                    const next = Qt.rect(box.x, box.y, box.width, box.height)
                    const changed = dx || dy
                    dx = 0
                    dy = 0
                    if (changed && control.setGeometry(id, next))
                        control.moved(id, next)
                    if (Math.abs(pt.x - start.x) + Math.abs(pt.y - start.y) > 4)
                        control.dropped(id, pt.x, pt.y)
                }
            }
            ETextButton {
                id: closeButton

                text: "×"
                width: 32
                height: 32
                anchors.right: parent.right
                visible: control.closable && box.document.closable !== false

                onClicked: control.close(box.document.id)
            }
            Loader {
                property var document: box.document

                anchors.margins: 10
                anchors.fill: parent
                anchors.topMargin: 40
                sourceComponent: control.documentDelegate || body
            }
            MouseArea {
                id: handle

                property real dx: 0
                property real dy: 0
                property point start

                width: 18
                height: 18
                preventStealing: true
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                cursorShape: Qt.SizeFDiagCursor

                onCanceled: {
                    dx = 0
                    dy = 0
                }
                onPressed: function(mouse) {
                    control.activate(box.document.id)
                    start = mapToItem(control, mouse.x, mouse.y)
                }
                onReleased: {
                    const next = Qt.rect(box.x, box.y, box.width, box.height)
                    dx = 0
                    dy = 0
                    if (control.setGeometry(box.document.id, next))
                        control.resized(box.document.id, next)
                }
                onPositionChanged: function(mouse) {
                    if (!pressed)
                        return
                    const p = mapToItem(control, mouse.x, mouse.y)
                    dx = Math.min(control.width - box.x - box.frame.width,
                        Math.max(control.minimumWidth - box.frame.width, p.x - start.x))
                    dy = Math.min(control.height - box.y - box.frame.height,
                        Math.max(control.minimumHeight - box.frame.height, p.y - start.y))
                }

                EText {
                    text: "◢"
                    opacity: 0.45
                    anchors.centerIn: parent
                }
            }
        }
    }
    Component {
        id: body

        EText {
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: String(document.text || "")
        }
    }
}
