import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_fonts() {
        const picker = createTemporaryObject(fonts, root, {families: ["Arial", "Consolas"]})
        verify(!picker.choose("", 12, Font.Bold, false))
        verify(!picker.choose("Arial", -1, Font.Bold, false))
        verify(picker.choose("Arial", 18, Font.Bold, true))
        compare(picker.preview.font.pointSize, 18)
        compare(picker.preview.font.bold, true)
        compare(picker.preview.font.italic, true)
    }

    function test_wheels() {
        const wheels = createTemporaryObject(wheel, root)
        wheels.columns = [[0, {value: 1, disabled: true}, 2], function(values) {
            return values[0] === 0 ? ["a", "b"] : ["c", "d"]
        }]
        compare(wheels.selectedValues.join(), "0,a")
        verify(!wheels.select(0, 1))
        verify(wheels.step(1, 1))
        compare(wheels.selectedValues.join(), "0,b")
        verify(wheels.step(0, 1))
        compare(wheels.value.join(), "2,c")
        verify(!wheels.step(4, 1))
        wheels.columns = [[], ["a"]]
        compare(wheels.selectedValues[0], null)
    }

    function test_cascade() {
        const panel = createTemporaryObject(cascade, root)
        panel.options = [{value: 0, label: "A", children: [{value: 1, label: "B"}]}, {value: 2, disabled: true, label: "C"}]
        verify(panel.selectLevel(0, 0))
        verify(panel.selectLevel(1, 0))
        compare(panel.value.join(","), "0,1")
        verify(!panel.commitPath([2]))
        panel.clearSelection()
        panel.multiple = true
        verify(panel.checkPath([0], true))
        compare(panel.checkedState([0]), 2)
        compare(panel.value[0].join(","), "0,1")
        panel.options = [{value: "new", label: "new"}]
        verify(panel.selectLevel(0, 0))
    }

    function test_dropdown() {
        const picker = createTemporaryObject(multi, root)
        picker.columns = [{key: "id", label: "ID", width: 60}, {key: "label", label: "Title", width: 160}]
        picker.rows = [{id: 1, label: "first", disabled: true}, {id: 0, label: "second"}, null]
        verify(!picker.selectRow(0))
        verify(picker.open())
        tryCompare(picker.popup, "opened", true)
        compare(picker.highlightedIndex, 1)
        picker.query = "SEC"
        compare(picker.filteredRows.length, 1)
        verify(picker.selectRow(0))
        compare(picker.value, 0)
        compare(picker.text, "second")
        picker.query = "n/a"
        verify(!picker.selectRow(0))
    }

    function test_schema() {
        const form = createTemporaryObject(schema, root, {model: {ask: false, qty: 0, name: ""}})
        form.schema = [{prop: "ask", type: "switch"}, {prop: "name", required: true,
            visible: function(m) { return m.ask }}, {prop: "qty", type: "number"},
            {prop: "mode", type: "select", options: ["a", "b"]}, {prop: "day", type: "date"},
            {prop: "name"}, {prop: "constructor.name"}, null]
        compare(form.definitions.length, 5)
        compare(form.fields.length, 5)
        verify(form.validate())
        verify(!form.edit("extra", 1))
        form.linkFields = function(prop, value) {
            return prop === "ask" ? {qty: value ? 25 : 0} : {}
        }
        verify(form.edit("ask", true))
        compare(form.model.qty, 25)
        compare(form.editorFor("qty").numberValue, 25)
        verify(!form.validate())
        verify(form.edit("name", "A"))
        compare(form.editorFor("name").text, "A")
        verify(form.validate())
        verify(form.edit("ask", false))
        compare(form.editorFor("qty").numberValue, 0)
    }

    width: 800
    height: 600
    visible: true
    when: windowShown
    name: "FieldExtensions"

    Component {
        id: cascade

        ECascaderPanel {}
    }
    Component {
        id: schema

        ESchemaForm {}
    }
    Component {
        id: multi

        EMultiColumnSelect {}
    }
    Component {
        id: wheel

        EWheelPicker {}
    }
    Component {
        id: fonts

        EFontPicker {}
    }
}
