import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property int rowCount: 40
    property int cellHeight: 32
    property int cellWidth: 100
    property int columnCount: 12
    property int currentSheet: 0
    property bool readOnly: false
    property string currentCell: "A1"
    property var sheets: [{name: "Sheet1", cells: {}}]

    readonly property int rows: Math.max(1, Math.min(100000, rowCount))
    readonly property string formula: rawValue(currentCell, currentSheet)
    readonly property int columns: Math.max(1, Math.min(512, columnCount))
    readonly property var sheet: Array.isArray(sheets) && sheets[currentSheet] ? sheets[currentSheet] : null

    signal edited(int sheetIndex, string address, string input)

    function select(index, key) {
        if (!enabled || !Number.isInteger(index) || !Array.isArray(sheets)
            || !sheets[index] || !coordinates(key))
            return false
        currentSheet = index
        if (currentCell === key)
            grid.showSelection()
        else
            currentCell = key
        return true
    }

    function rawValue(key, index) {
        const page = Array.isArray(sheets) ? sheets[index === undefined ? currentSheet : index] : null
        return page && page.cells && Object.prototype.hasOwnProperty.call(page.cells, key)
            && page.cells[key] !== null ? String(page.cells[key]) : ""
    }

    function address(row, column) {
        if (!Number.isInteger(row) || row < 0 || row >= 100000
            || !Number.isInteger(column) || column < 0 || column >= 512)
            return ""
        let result = ""
        for (let n = column + 1; n > 0; n = Math.floor((n - 1) / 26))
            result = String.fromCharCode(65 + (n - 1) % 26) + result
        return result + (row + 1)
    }

    function coordinates(key) {
        if (typeof key !== "string")
            return null
        const m = /^([A-Z]{1,3})([1-9]\d{0,5})$/.exec(key)
        if (!m)
            return null
        let col = 0
        for (let i = 0; i < m[1].length; ++i)
            col = col * 26 + m[1].charCodeAt(i) - 64
        return col <= columns && Number(m[2]) <= rows ? {row: Number(m[2]) - 1, col: col - 1} : null
    }

    function addSheet(name) {
        if (!enabled || readOnly || !Array.isArray(sheets) || typeof name !== "string" || !name.trim()
            || /[\\\/?*\[\]:!]/.test(name) || sheets.some(function(item) { return item && item.name === name }))
            return false
        sheets = sheets.concat([{name: name, cells: {}}])
        return select(sheets.length - 1, "A1")
    }

    function setCell(key, value, index) {
        const page = index === undefined ? currentSheet : index
        if (!enabled || readOnly || !Array.isArray(sheets) || !Number.isInteger(page)
            || !sheets[page] || typeof key !== "string" || !coordinates(key)
            || (typeof value !== "string" && !Number.isFinite(value)))
            return false
        const next = sheets.slice()
        const cells = Object.assign({}, next[page].cells)
        if (value === "")
            delete cells[key]
        else
            cells[key] = String(value)
        next[page] = Object.assign({}, next[page], {cells: cells})
        sheets = next
        edited(page, key, String(value))
        return true
    }

    function cellValue(key, index) {
        const cache = new Map()
        const visiting = new Set()
        const cellPattern = /^(?:(?:'((?:[^']|'')+)'|([a-z_][a-z_0-9]*))!)?(\$?[a-z]+\$?\d+)/i
        const area = new RegExp(cellPattern.source + "(?:\\s*:\\s*(\\$?[a-z]+\\$?\\d+))?(?=\\s*[,)])", "i")
        let budget = 20000
        function target(match, page) {
            const name = match[1] ? match[1].replace(/''/g, "'") : match[2]
            return name ? sheets.findIndex(function(item) { return item && item.name === name }) : page
        }
        function addressOf(token) {
            return token.replace(/\$/g, "").toUpperCase()
        }
        function number(value) {
            if (value === "")
                return 0
            if (!isFinite(Number(value)))
                throw "#VALUE!"
            return Number(value)
        }
        function compute(page, ref) {
            const tag = page + ":" + ref
            if (cache.has(tag))
                return cache.get(tag)
            if (visiting.has(tag))
                throw "#CYCLE!"
            if (visiting.size >= 80 || --budget < 0)
                throw "#LIMIT!"
            if (!Array.isArray(sheets) || !Number.isInteger(page) || !sheets[page] || !coordinates(ref))
                throw "#REF!"
            const input = rawValue(ref, page)
            if (input[0] !== "=")
                return input !== "" && input.trim() && isFinite(Number(input)) ? Number(input) : input
            visiting.add(tag)
            const source = input.slice(1)
            if (source.length > 2048)
                throw "#LIMIT!"
            let pos = 0
            function take(pattern) {
                while (/\s/.test(source.charAt(pos)) && pos < source.length)
                    ++pos
                const m = pattern.exec(source.slice(pos))
                if (m)
                    pos += m[0].length
                return m
            }
            function primary(depth) {
                if (depth > 48 || --budget < 0)
                    throw "#LIMIT!"
                if (take(/^\+/))
                    return primary(depth + 1)
                if (take(/^-/))
                    return -primary(depth + 1)
                if (take(/^\(/)) {
                    const result = sum(depth + 1)
                    if (!take(/^\)/))
                        throw "#ERROR!"
                    return result
                }
                const literal = take(/^(?:\d+(?:\.\d*)?|\.\d+)(?:e[+-]?\d+)?/i)
                if (literal)
                    return Number(literal[0])
                const fn = take(/^(SUM|AVERAGE|MIN|MAX|COUNT|PRODUCT|MEDIAN|ABS|SQRT|ROUND)\s*\(/i)
                if (fn) {
                    const method = fn[1].toUpperCase()
                    if (method === "ABS" || method === "SQRT" || method === "ROUND") {
                        const value = sum(depth + 1)
                        if (method === "ROUND" && !take(/^,/))
                            throw "#ERROR!"
                        const digits = method === "ROUND" ? sum(depth + 1) : 0
                        if (!take(/^\)/))
                            throw "#ERROR!"
                        if (!isFinite(value) || !Number.isInteger(digits) || Math.abs(digits) > 15)
                            throw "#NUM!"
                        if (method === "ABS")
                            return Math.abs(value)
                        if (method === "SQRT") {
                            if (value < 0)
                                throw "#NUM!"
                            return Math.sqrt(value)
                        }
                        function shift(n, places) {
                            const parts = String(n).split("e")
                            return Number(parts[0] + "e" + (Number(parts[1] || 0) + places))
                        }
                        const shifted = shift(Math.abs(value), digits)
                        if (shifted >= 1e16)
                            return value
                        const rounded = shift(Math.round(shifted), -digits)
                        return value < 0 ? -rounded : rounded
                    }
                    const values = []
                    do {
                        const range = take(area)
                        if (!range) {
                            values.push(sum(depth + 1))
                            continue
                        }
                        const sourceSheet = target(range, page)
                        const a = coordinates(addressOf(range[3]))
                        const b = range[4] ? coordinates(addressOf(range[4])) : a
                        if (!a || !b)
                            throw "#REF!"
                        for (let r = Math.min(a.row, b.row); r <= Math.max(a.row, b.row); r++) {
                            for (let c = Math.min(a.col, b.col); c <= Math.max(a.col, b.col); c++) {
                                const entry = compute(sourceSheet, address(r, c))
                                if (typeof entry === "number")
                                    values.push(entry)
                            }
                        }
                    } while (take(/^,/))
                    if (!take(/^\)/))
                        throw "#ERROR!"
                    if (method === "COUNT")
                        return values.length
                    if (method === "MIN" || method === "MAX")
                        return !values.length ? 0 : values.reduce(method === "MAX"
                            ? function(a, b) { return Math.max(a, b) } : function(a, b) { return Math.min(a, b) })
                    if (method === "PRODUCT")
                        return values.length ? values.reduce(function(a, b) { return a * b }) : 0
                    if (method === "MEDIAN") {
                        if (!values.length)
                            throw "#NUM!"
                        values.sort(function(a, b) { return a - b })
                        const mid = Math.floor(values.length / 2)
                        return values.length % 2 ? values[mid] : values[mid - 1] / 2 + values[mid] / 2
                    }
                    const total = values.reduce(function(a, b) { return a + b }, 0)
                    if (method === "AVERAGE" && !values.length)
                        throw "#DIV/0!"
                    return method === "AVERAGE" ? total / values.length : total
                }
                const reference = take(cellPattern)
                if (!reference)
                    throw "#ERROR!"
                return number(compute(target(reference, page), addressOf(reference[3])))
            }
            function product(depth) {
                let result = primary(depth)
                let sign = take(/^[*/]/)
                while (sign) {
                    const right = primary(depth)
                    if (!right && sign[0] === "/")
                        throw "#DIV/0!"
                    result = sign[0] === "*" ? result * right : result / right
                    sign = take(/^[*/]/)
                }
                return result
            }
            function sum(depth) {
                let result = product(depth)
                let sign = take(/^[+-]/)
                while (sign) {
                    result += (sign[0] === "+" ? 1 : -1) * product(depth)
                    sign = take(/^[+-]/)
                }
                return result
            }
            const result = sum(0)
            if (source.slice(pos).trim())
                throw "#ERROR!"
            if (!isFinite(result))
                throw "#NUM!"
            visiting.delete(tag)
            cache.set(tag, result)
            return result
        }
        try {
            return compute(index === undefined ? currentSheet : index, key)
        } catch (error) {
            return typeof error === "string" ? error : "#ERROR!"
        }
    }

    implicitWidth: 640
    implicitHeight: 328

    Component.onCompleted: grid.showSelection()
    onCurrentCellChanged: if (grid)
        grid.showSelection()

    Row {
        id: toolbar

        spacing: 6
        width: parent.width

        ESelect {
            currentIndex: control.currentSheet
            width: Math.min(142, parent.width * 0.28)
            model: Array.isArray(control.sheets) ? control.sheets.map(function(page) {
                return page && page.name || ""
            }) : []

            onActivated: function(index) { control.select(index, "A1") }
        }
        EButton {
            text: "+"
            enabled: !control.readOnly
            Accessible.name: ELocale.texts.AddSheet

            onClicked: {
                let i = control.sheets.length + 1
                while (control.sheets.some(function(sheet) { return sheet && sheet.name === "Sheet" + i }))
                    ++i
                control.addSheet("Sheet" + i)
            }
        }
        EText {
            width: 66
            text: control.currentCell + "  ƒx"
            anchors.verticalCenter: parent.verticalCenter
        }
        EInput {
            id: bar

            selectByMouse: true
            text: control.formula
            readOnly: control.readOnly
            width: Math.max(0, parent.width - x)

            onEditingFinished: if (text !== control.formula)
                control.setCell(control.currentCell, text)
            Keys.onEscapePressed: {
                text = Qt.binding(function() { return control.formula })
                grid.forceActiveFocus()
            }
        }
    }
    Flickable {
        id: grid

        readonly property real cw: Math.max(48, control.cellWidth)
        readonly property real ch: Math.max(24, control.cellHeight)
        readonly property int firstRow: Math.max(0, Math.floor(contentY / ch))
        readonly property int firstCol: Math.max(0, Math.floor(contentX / cw) - 1)
        readonly property int visibleRows: Math.max(0, Math.min(control.rows - firstRow + 1, Math.ceil(height / ch) + 2))
        readonly property int visibleCols: Math.max(0, Math.min(control.columns - firstCol + 1, Math.ceil(width / cw) + 4))

        function showSelection() {
            const point = control.coordinates(control.currentCell)
            if (!point || width <= 0 || height <= 0)
                return
            const x0 = 46 + point.col * cw
            const y0 = (point.row + 1) * ch
            contentX = Math.max(x0 + cw - width, Math.min(contentX, point.col ? x0 : 0))
            contentY = Math.max(y0 + ch - height, Math.min(contentY, point.row ? y0 : 0))
        }

        clip: true
        anchors.fill: parent
        ScrollBar.vertical: ScrollBar {}
        ScrollBar.horizontal: ScrollBar {}
        anchors.topMargin: toolbar.height + 8
        boundsBehavior: Flickable.StopAtBounds
        contentHeight: ch * (control.rows + 1)
        contentWidth: 46 + cw * control.columns

        Repeater {
            model: grid.visibleCols * grid.visibleRows

            Rectangle {
                id: cell

                readonly property bool header: row === 0 || column === 0
                readonly property bool selected: !header && key === control.currentCell
                readonly property string key: header ? "" : control.address(row - 1, column - 1)
                readonly property int column: grid.firstCol + index % Math.max(grid.visibleCols, 1)
                readonly property int row: grid.firstRow + Math.floor(index / Math.max(grid.visibleCols, 1))

                height: grid.ch
                y: row * grid.ch
                border.width: selected ? 2 : 1
                width: column === 0 ? 46 : grid.cw
                x: column === 0 ? 0 : 46 + (column - 1) * grid.cw
                color: header ? (ETheme.dark ? "#34383e" : "#eef2f8")
                    : EPaletteManager.ThemePalette.surfaceComponent(ETheme.dark)
                border.color: selected ? EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                    : EPaletteManager.ThemePalette.borderDefault(ETheme.dark)

                EText {
                    anchors.margins: 5
                    anchors.fill: parent
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: cell.header ? Text.AlignHCenter : Text.AlignLeft
                    text: row === 0 ? column ? control.address(0, column - 1).slice(0, -1) : ""
                        : column === 0 ? String(row) : String(control.cellValue(cell.key))
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: !cell.header

                    onClicked: {
                        grid.forceActiveFocus()
                        control.select(control.currentSheet, cell.key)
                    }
                    onDoubleClicked: {
                        control.select(control.currentSheet, cell.key)
                        bar.forceActiveFocus()
                        bar.selectAll()
                    }
                }
            }
        }
    }
}
