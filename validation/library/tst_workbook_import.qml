import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function test_reject_data() {
        return [{tag: "duplicate"}, {tag: "wrong-row"}, {tag: "not-a-number"}]
    }

    function test_import_data() {
        return [{tag: "blank", score: ""}, {tag: "boolean", score: true}, {tag: "chart-first", score: 42}]
    }

    function importSheet(table, name) {
        let imported
        table.importData(Qt.resolvedUrl("data/" + name + ".xlsx"), {type: "xlsx"}).then(function(ok) {
            imported = ok
        })
        tryVerify(function() { return imported !== undefined })
        return imported
    }

    function test_import(data) {
        const table = createTemporaryObject(tableComponent, testCase)
        verify(table !== null)
        verify(importSheet(table, data.tag))
        compare(table.model.length, 1)
        compare(table.model[0].name, "Alice")
        compare(table.model[0].score, data.score)
    }

    function test_reject(data) {
        const table = createTemporaryObject(tableComponent, testCase)
        table.model = [{name: "Original", score: 75}]
        let errors = 0
        table.operationFailed.connect(function(action, message) {
            if (action === "import" && message)
                ++errors
        })
        verify(!importSheet(table, data.tag))
        compare(errors, 1)
        compare(table.model.length, 1)
        compare(table.model[0].name, "Original")
        verify(importSheet(table, "chart-first"))
        compare(table.model[0].score, 42)
        compare(errors, 1)
    }

    function test_exportRecovery() {
        const table = createTemporaryObject(tableComponent, testCase)
        const url = Qt.resolvedUrl("data/export.xlsx")
        const text = "one\r\ntwo\rthree\nfour & < >"
        let errors = 0
        table.operationFailed.connect(function(action, message) {
            if (action === "export" && message)
                ++errors
        })
        table.model = [{name: text, score: 1}]
        verify(table.exportData(url, {type: "xlsx"}))
        for (const code of [0, 1, 0xd800, 0xffff]) {
            table.model = [{name: "bad" + String.fromCharCode(code), score: 2}]
            verify(!table.exportData(url, {type: "xlsx"}))
            compare(ETableIO.readWorkbook(url).matrix[1][0], text)
        }
        compare(errors, 4)
        table.model = [{name: "Recovered", score: 3}]
        verify(table.exportData(url, {type: "xlsx"}))
        compare(ETableIO.readWorkbook(url).matrix[1][0], "Recovered")
        compare(errors, 4)
    }

    Component {
        id: tableComponent

        ETable {
            columns: [{prop: "name"}, {prop: "score"}]
        }
    }
}
