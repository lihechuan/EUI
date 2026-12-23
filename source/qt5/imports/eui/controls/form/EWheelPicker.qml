import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property var value: []
    property var columns: []
    property int rowHeight: 36
    property int visibleRows: 5

    readonly property var selection: resolve(value)
    readonly property var selectedValues: selection.values

    signal changed(var values, int column)

    function key(item) {
        return item && typeof item === "object" ? item.value : item
    }

    function label(item) {
        return String(item && item.label !== undefined ? item.label : key(item))
    }

    function step(column, delta) {
        const options = selection.options[column]
        if (!options || (delta !== -1 && delta !== 1))
            return false
        for (let i = selection.indices[column] + delta; i >= 0 && i < options.length; i += delta) {
            if (select(column, i))
                return true
        }
        return false
    }

    function select(column, row) {
        if (!enabled || !Number.isInteger(column) || !Number.isInteger(row))
            return false
        const options = selection.options[column]
        if (!options || row < 0 || row >= options.length || (options[row] && options[row].disabled))
            return false
        const next = selectedValues.slice()
        next[column] = key(options[row])
        value = resolve(next).values
        changed(value.slice(), column)
        return true
    }

    function resolve(requested) {
        const values = []
        const indices = []
        const options = []
        const list = Array.isArray(columns) ? columns : []
        for (let col = 0; col < list.length; col++) {
            const raw = typeof list[col] === "function" ? list[col](values.slice()) : list[col]
            const choices = Array.isArray(raw) ? raw.filter(function(item) {
                return item !== null && control.key(item) !== undefined
            }) : []
            const wanted = Array.isArray(requested) ? requested[col] : undefined
            let row = choices.findIndex(function(item) {
                return (!item || !item.disabled) && control.key(item) === wanted
            })
            if (row < 0)
                row = choices.findIndex(function(item) { return !item || !item.disabled })
            values.push(row < 0 ? null : key(choices[row]))
            indices.push(row)
            options.push(choices)
        }
        return {options: options, indices: indices, values: values}
    }

    implicitWidth: 300
    implicitHeight: Math.max(1, visibleRows) * Math.max(1, rowHeight)

    Rectangle {
        radius: 6
        opacity: 0.1
        width: parent.width
        height: Math.max(1, control.rowHeight)
        anchors.verticalCenter: parent.verticalCenter
        color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
    }
    Row {
        anchors.fill: parent

        Repeater {
            model: control.selection.options.length

            ListView {
                id: wheel

                readonly property int column: index
                readonly property real stride: Math.max(1, control.rowHeight)
                readonly property int chosen: control.selection.indices[column] === undefined
                    ? -1 : control.selection.indices[column]

                function alignSelection() {
                    if (!moving && chosen >= 0)
                        contentY = originY + chosen * stride - topMargin
                }

                clip: true
                currentIndex: chosen
                activeFocusOnTab: true
                height: control.height
                bottomMargin: topMargin
                keyNavigationEnabled: false
                snapMode: ListView.SnapToItem
                boundsBehavior: Flickable.StopAtBounds
                topMargin: Math.max(0, (height - stride) / 2)
                model: control.selection.options[column] || []
                width: control.width / Math.max(1, control.selection.options.length)
                delegate: EText {
                    width: wheel.width
                    height: wheel.stride
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: control.label(modelData)
                    font.bold: index === wheel.chosen
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    type: index === wheel.chosen ? "primary" : ""
                    opacity: modelData && modelData.disabled ? 0.32 : 1

                    MouseArea {
                        anchors.fill: parent

                        onClicked: {
                            wheel.forceActiveFocus()
                            control.select(wheel.column, index)
                        }
                    }
                }

                Keys.onUpPressed: control.step(column, -1)
                Keys.onDownPressed: control.step(column, 1)
                onModelChanged: Qt.callLater(alignSelection)
                onChosenChanged: Qt.callLater(alignSelection)
                onTopMarginChanged: Qt.callLater(alignSelection)
                Component.onCompleted: Qt.callLater(alignSelection)
                onMovementEnded: {
                    const row = Math.round((contentY - originY + topMargin) / stride)
                    control.select(column, row)
                    Qt.callLater(alignSelection)
                }
            }
        }
    }
}
