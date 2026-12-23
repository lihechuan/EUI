import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property int gap: 10
    property var panels: []
    property int columns: 12
    property int rowHeight: 68
    property bool editable: true
    property Component panelDelegate: null

    readonly property bool valid: validate(panels)
    readonly property real stride: (width + gap) / Math.max(1, columns)
    readonly property int rowCount: !valid ? 0 : panels.reduce(function(rows, p) {
        return Math.max(rows, p.y + p.h)
    }, 0)

    signal conflict(var id)
    signal moved(var panel)
    signal resized(var panel)

    function saveLayout() {
        return valid ? JSON.stringify(panels) : ""
    }

    function movePanel(id, x, y) {
        return change(id, {x: x, y: y}, false)
    }

    function resizePanel(id, w, h) {
        return change(id, {w: w, h: h}, true)
    }

    function restoreLayout(data) {
        try {
            const next = typeof data === "string" ? JSON.parse(data) : data
            if (!validate(next))
                return false
            panels = next.slice()
            return true
        } catch (error) {
            return false
        }
    }

    function change(id, patch, resize) {
        if (!enabled || !editable || !valid)
            return false
        const i = panels.findIndex(function(p) { return p.id === id })
        if (i < 0 || panels[i].locked)
            return false
        const next = panels.slice()
        const item = Object.assign({}, next[i], patch)
        next[i] = item
        if (!validate(next)) {
            conflict(id)
            return false
        }
        panels = next
        if (resize)
            resized(item)
        else
            moved(item)
        return true
    }

    function validate(layout) {
        if (!Array.isArray(layout) || columns < 1 || rowHeight < 1 || gap < 0)
            return false
        for (let i = 0; i < layout.length; ++i) {
            const a = layout[i]
            if (!a || (typeof a.id !== "string" && !Number.isSafeInteger(a.id)) || a.id === ""
                || ![a.x, a.y, a.w, a.h].every(Number.isSafeInteger)
                || a.x < 0 || a.y < 0 || a.w < 1 || a.h < 1 || a.x + a.w > columns
                || (a.y + a.h) * (rowHeight + gap) > 2147483647)
                return false
            for (let j = 0; j < i; ++j) {
                const b = layout[j]
                if (a.id === b.id || (a.x < b.x + b.w && b.x < a.x + a.w
                    && a.y < b.y + b.h && b.y < a.y + a.h))
                    return false
            }
        }
        return true
    }

    implicitWidth: 680
    implicitHeight: Math.max(0, rowCount * (rowHeight + gap) - gap)

    Repeater {
        model: control.valid ? control.panels.length : 0

        ERectangle {
            id: card

            property int dx: 0
            property int dy: 0

            readonly property var panel: control.panels[index] || ({})
            readonly property bool movable: control.editable && !panel.locked

            radius: 8
            clip: true
            border.width: 1
            opacity: z > 0 ? 0.8 : 1
            z: drag.pressed || grip.pressed ? 2 : 0
            x: Math.round((panel.x + (drag.pressed ? dx : 0)) * control.stride)
            y: (panel.y + (drag.pressed ? dy : 0)) * (control.rowHeight + control.gap)
            width: Math.max(1, Math.round((panel.w + (grip.pressed ? dx : 0)) * control.stride - control.gap))
            height: Math.max(1, (panel.h + (grip.pressed ? dy : 0)) * (control.rowHeight + control.gap) - control.gap)

            EText {
                y: 7
                x: 12
                elide: Text.ElideRight
                textFormat: Text.PlainText
                width: Math.max(0, parent.width - 24)
                text: String(card.panel.title || card.panel.id)
                color: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
            }
            Loader {
                property var panel: card.panel

                anchors.margins: 12
                anchors.fill: parent
                anchors.topMargin: 32
                sourceComponent: control.panelDelegate || defaultPanel
            }
            MouseArea {
                id: drag

                property point origin

                height: 30
                width: parent.width
                enabled: card.movable
                preventStealing: true
                cursorShape: Qt.SizeAllCursor

                onPressed: function(mouse) {
                    origin = mapToItem(control, mouse.x, mouse.y)
                    card.dx = 0
                    card.dy = 0
                }
                onReleased: if (card.dx || card.dy)
                    control.movePanel(card.panel.id, card.panel.x + card.dx, card.panel.y + card.dy)
                onPositionChanged: function(mouse) {
                    if (pressed) {
                        const pt = mapToItem(control, mouse.x, mouse.y)
                        card.dx = Math.round((pt.x - origin.x) / control.stride)
                        card.dy = Math.round((pt.y - origin.y) / (control.rowHeight + control.gap))
                    }
                }
            }
            MouseArea {
                id: grip

                property point origin

                width: 20
                height: 20
                preventStealing: true
                visible: card.movable
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                cursorShape: Qt.SizeFDiagCursor

                onPressed: function(mouse) {
                    origin = mapToItem(control, mouse.x, mouse.y)
                    card.dx = 0
                    card.dy = 0
                }
                onReleased: if (card.dx || card.dy)
                    control.resizePanel(card.panel.id, card.panel.w + card.dx, card.panel.h + card.dy)
                onPositionChanged: function(mouse) {
                    if (pressed) {
                        const pt = mapToItem(control, mouse.x, mouse.y)
                        card.dx = Math.round((pt.x - origin.x) / control.stride)
                        card.dy = Math.round((pt.y - origin.y) / (control.rowHeight + control.gap))
                    }
                }

                EText {
                    text: "◢"
                    opacity: 0.4
                    anchors.centerIn: parent
                }
            }
        }
    }
    Component {
        id: defaultPanel

        EText {
            font.bold: true
            font.pixelSize: 22
            elide: Text.ElideRight
            textFormat: Text.PlainText
            verticalAlignment: Text.AlignVCenter
            text: panel.value === undefined ? "" : String(panel.value)
        }
    }
}
