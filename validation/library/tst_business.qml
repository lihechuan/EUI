import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_spreadsheetBounds() {
        const sheet = createTemporaryObject(book, root)
        compare(sheet.address(0, -1), "")
        compare(sheet.address(-1, 0), "")
        compare(sheet.address(100000, 0), "")
        compare(sheet.address(0, 512), "")
        compare(sheet.address(0, 1.25), "")
        compare(sheet.address(99999, 511), "SR100000")
        compare(sheet.cellValue("A1", 0.5), "#REF!")
        compare(sheet.cellValue(["A1"]), "#REF!")
        sheet.rowCount = 10000
        verify(sheet.setCell("A1", "=SUM(D1:L10000)"))
        compare(sheet.cellValue("A1"), "#LIMIT!")
    }

    function test_dashboard() {
        const board = createTemporaryObject(dashboard, root)
        board.panels = [{id: 0, x: 0, y: 0, w: 4, h: 2}, {id: 1, x: 4, y: 0, w: 4, h: 2}]
        verify(board.valid)
        const before = board.saveLayout()
        verify(!board.movePanel(0, 1, 1))
        verify(!board.resizePanel(1, 9, 1))
        verify(!board.restoreLayout("invalid"))
        compare(board.saveLayout(), before)
        verify(board.movePanel(1, 4, 2))
        verify(board.resizePanel(0, 12, 2))
        compare(board.rowCount, 4)
        verify(board.restoreLayout(before))
        compare(board.rowCount, 2)
        verify(!board.movePanel(1, NaN, 2))
    }

    function test_spreadsheetViewport() {
        const sheet = createTemporaryObject(book, root, {width: 540, height: 260})
        let grid = null
        for (let i = 0; i < sheet.children.length; ++i) {
            if (sheet.children[i] instanceof Flickable)
                grid = sheet.children[i]
        }
        verify(!!grid)
        verify(sheet.select(0, "B2"))
        compare(grid.contentX, 0)
        compare(grid.contentY, 0)
        verify(sheet.select(0, "L40"))
        tryVerify(function() { return grid.atXEnd && grid.atYEnd })
        verify(sheet.select(0, "A1"))
        tryVerify(function() { return grid.atXBeginning && grid.atYBeginning })
        verify(!sheet.select(0, ["A1"]))
        verify(!sheet.select(0, "L41"))
        verify(!sheet.select(-1, "B2"))
        compare(sheet.currentCell, "A1")
    }

    function test_crossSheetRange() {
        const sheet = createTemporaryObject(book, root)
        verify(sheet.setCell("A1", 3))
        verify(sheet.setCell("A2", 6))
        verify(sheet.setCell("A3", "sample"))
        verify(sheet.addSheet("O'Brien"))
        verify(sheet.setCell("A1", "=SUM(Sheet1!A1:A3)"))
        compare(sheet.cellValue("A1"), 9)
        verify(sheet.setCell("A2", "=AVERAGE(Sheet1!A3:A1)"))
        compare(sheet.cellValue("A2"), 4.5)
        verify(sheet.setCell("B1", "=SUM('O''Brien'!A1:A2)+Sheet1!A1", 0))
        compare(sheet.cellValue("B1", 0), 16.5)
        verify(sheet.setCell("A1", 4, 0))
        compare(sheet.cellValue("B1", 0), 19)
        verify(sheet.setCell("C1", "=SUM(Missing!A1:A3)"))
        compare(sheet.cellValue("C1"), "#REF!")
        verify(sheet.setCell("A2", "='O''Brien'!A1", 0))
        compare(sheet.cellValue("A1"), "#CYCLE!")
    }

    function test_pivotColumnNames() {
        const panel = createTemporaryObject(pivot, root, {fields: ["name", "team", "qty"]})
        panel.rows = ["name", "East", "A.B", "", "__proto__", "pivot1"].map(function(value, i) {
            return {name: "Alpha", team: value, qty: i + 1}
        })
        verify(panel.assign("row", "name"))
        verify(panel.assign("column", "team"))
        verify(panel.assign("value", "qty"))
        const result = panel.result
        const row = result.rows[0]
        compare(row.name, "Alpha")
        compare(row.East, 2)
        compare(row.pivot1, 6)
        compare(result.columns.length, 7)
        for (let i = 1; i < result.columns.length; ++i) {
            const column = result.columns[i]
            compare(column.label, panel.rows[i - 1].team)
            verify(column.prop.length > 0 && column.prop.indexOf(".") < 0)
            compare(row[column.prop], i)
        }
    }

    function test_pivot() {
        const panel = createTemporaryObject(pivot, root)
        panel.fields = ["city", "team", "qty"]
        panel.rows = [{city: "NH", team: "A", qty: 3}, {city: "NH", team: "A", qty: 1},
            {city: "NH", team: "B", qty: 7}, {city: "SH", team: "B", qty: 0}]
        verify(panel.assign("row", "city"))
        verify(panel.assign("column", "team"))
        verify(panel.assign("value", "qty"))
        compare(panel.result.columns.length, 3)
        compare(panel.result.rows.length, 2)
        compare(panel.result.rows[0].A, 4)
        compare(panel.result.rows[1].B, 0)
        panel.method = "avg"
        compare(panel.result.rows[0].A, 2)
        verify(panel.filter("team", "A"))
        compare(panel.result.rows.length, 1)
        verify(!panel.filter("missing", 2))
        verify(panel.filter("team", undefined))
        panel.method = "max"
        compare(panel.result.rows[0].A, 3)
    }

    function test_moreFormulas() {
        const sheet = createTemporaryObject(book, root)
        verify(sheet.setCell("A1", 3))
        verify(sheet.setCell("A2", -3))
        verify(sheet.setCell("A3", 4))
        verify(sheet.setCell("A4", "note"))
        const cases = [["=PRODUCT(A1:A4, 2)", -72],
            ["=MEDIAN(A1:A4)", 3],
            ["=MEDIAN(10,1,8,2)", 5],
            ["=MEDIAN(A4:A5)", "#NUM!"],
            ["=PRODUCT(A4:A5)", 0],
            ["=SQRT(ABS(A2)*A1)", 3],
            ["=round(-12.75,1)", -12.8],
            ["=ROUND(125,-1)", 130],
            ["=ROUND(1.005,2)", 1.01],
            ["=ROUND(-1.005,2)", -1.01],
            ["=ROUND(1.00499,2)", 1],
            ["=ROUND(5e-9,8)", 1e-8],
            ["=COUNT(A1,A4,A5)", 1],
            ["=PRODUCT(A1,A5)", 3],
            ["=AVERAGE(A1, A4, $A$5)", 3],
            ["=SUM(A1+2, Sheet1!A4, A5)", 5],
            ["=SUM($A$1:$A3,ABS(A$2))", 7],
            ["=PRODUCT(Sheet1!$A$3,2)", 8],
            ["=SQRT(-1)", "#NUM!"],
            ["=ABS(1,2)", "#ERROR!"],
            ["=ROUND(2)", "#ERROR!"],
            ["=ROUND(2,1.5)", "#NUM!"],
            ["=ROUND(2,600)", "#NUM!"],
            ["=MEDIAN(B1:B2)", "#CYCLE!"],
            ["=ABS(A4)", "#VALUE!"]]
        for (const entry of cases) {
            verify(sheet.setCell("B1", entry[0]))
            compare(sheet.cellValue("B1"), entry[1], entry[0])
        }
    }

    function test_formulas() {
        const sheet = createTemporaryObject(book, root, {columnCount: 28, rowCount: 10000})
        compare(sheet.address(0, 26), "AA1")
        verify(!sheet.setCell("AC1", "1"))
        verify(sheet.setCell("A1", 3))
        verify(sheet.setCell("A2", "2"))
        verify(sheet.setCell("B1", "=A1+A2*4"))
        verify(sheet.setCell("B2", "=SUM(A1:A2,1)"))
        verify(sheet.setCell("C1", "=AVERAGE(A1:B2)"))
        compare(sheet.cellValue("B1"), 11)
        compare(sheet.cellValue("B2"), 6)
        compare(sheet.cellValue("C1"), 5.5)
        verify(sheet.setCell("A1", 5))
        compare(sheet.cellValue("C1"), 7)
        verify(sheet.addSheet("Totals"))
        verify(!sheet.addSheet("Totals"))
        verify(sheet.setCell("A1", "=Sheet1!C1 * (2+1)"))
        compare(sheet.cellValue("A1"), 21)
        verify(sheet.setCell("A1", 3, 0))
        compare(sheet.cellValue("A1"), 16.5)
        verify(sheet.setCell("B1", "=1/0"))
        compare(sheet.cellValue("B1"), "#DIV/0!")
        verify(sheet.setCell("B2", "=B3"))
        verify(sheet.setCell("B3", "=B2"))
        compare(sheet.cellValue("B2"), "#CYCLE!")
        verify(sheet.setCell("C2", "=anything()"))
        compare(sheet.cellValue("C2"), "#ERROR!")
        sheet.readOnly = true
        verify(!sheet.setCell("C2", 0))
    }

    width: 800
    height: 600
    visible: true
    name: "Business"
    when: windowShown

    Component {
        id: dashboard

        EDashboardLayout {}
    }
    Component {
        id: pivot

        EPivotPanel {}
    }
    Component {
        id: book

        ESpreadsheet {}
    }
}
