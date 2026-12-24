import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_segmentOrder() {
        const item = createTemporaryObject(segments, root, {model: ["A", "B", "C"]})
        verify(item.select(1))
        item.model = ["B", "C", "A"]
        compare(item.currentIndex, 0)
        compare(item.currentValue, "B")
        compare(item.value, "B")
    }

    function test_timeFormat() {
        const item = createTemporaryObject(time, root, {value: "09:00"})
        item.format = "HH:mm:ss"
        compare(item.value, "09:00")
        compare(item.currentText, "09:00:00")
        item.start = "08:00"
        item.step = 60
        compare(item.value, "09:00")
        compare(item.currentIndex, 1)
    }

    function test_segmentReset() {
        const item = createTemporaryObject(segments, root, {model: ["A", "B"]})
        verify(item.select(1))
        item.model = []
        compare(item.currentIndex, -1)
        compare(item.currentValue, null)
        item.model = [{value: "X", disabled: true}, "A", "B"]
        compare(item.currentIndex, 1)
        compare(item.currentValue, "A")
    }

    function test_objectValue() {
        const item = createTemporaryObject(picker, root, {valueRole: "", valueKey: "id"})
        item.value = item.model[2]
        compare(item.currentText, "C")
        item.model = [{id: 2, label: "Updated"}, {id: 0, label: "A"}]
        compare(item.value.id, 2)
        compare(item.currentText, "Updated")
        compare(item.currentIndex, 0)
    }

    function test_settingOptions() {
        const item = createTemporaryObject(setting, root, {value: "big"})
        compare(item.editor.currentText, "Large")
        verify(item.editor.selectValue("small"))
        compare(item.value, "small")
        item.value = "big"
        compare(item.editor.currentText, "Large")
        item.options = ["small", "big"]
        compare(item.editor.currentText, "big")
    }

    function test_loadingWhilePressed() {
        const item = createTemporaryObject(picker, root, {value: 0})
        item.forceActiveFocus()
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        keyClick(Qt.Key_Down)
        keyPress(Qt.Key_Space)
        item.loading = true
        keyRelease(Qt.Key_Space)
        item.loading = false
        verify(!item.pressed)
        compare(item.value, 0)
        item.popup.close()
    }

    function test_boundIndex() {
        const item = createTemporaryObject(bound, root)
        item.model = ["One", "Two", "Three", "Four"]
        compare(item.currentIndex, 1)
        item.position = 2
        compare(item.currentText, "Three")
        item.model = ["Uno", "Dos", "Tres", "Cuatro"]
        compare(item.currentText, "Tres")
        compare(item.value, "Tres")
        item.position = 3
        compare(item.value, "Cuatro")
    }

    function test_collapseBranch() {
        const item = createTemporaryObject(tree, root, {data: [
            {value: 1, label: "Parent", children: [{value: 2, label: "Child"}]}]})
        compare(item.isSelected(1), false)
        verify(item.checkNode(2, true))
        verify(item.toggleExpanded(1))
        compare(item.value, 2)
        compare(item.labelFor(item.value), "Child")
        verify(item.toggleExpanded(1))
        compare(item.currentText, "Child")
    }

    function test_calendarYear() {
        const calendar = createTemporaryObject(calendarPart, root)
        const selector = calendar.contentItem.children[1].children[1]
        calendar.shiftMonth(1)
        compare(calendar.year, 2027)
        compare(selector.currentText, "2027")
        selector.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(calendar.year, 2028)
        compare(selector.currentText, "2028")
        compare(selector.currentIndex, 100)
    }

    function test_disabledKeyboard() {
        const item = createTemporaryObject(picker, root, {value: 0})
        const changes = []
        item.changed.connect(function(value) { changes.push(value) })
        item.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(item.value, 2)
        item.loading = true
        keyClick(Qt.Key_Up)
        compare(item.value, 2)
        item.loading = false
        keyClick(Qt.Key_Up)
        compare(item.value, 0)
        compare(changes, [2, 0])
    }

    function test_loadingActivation() {
        const item = createTemporaryObject(picker, root, {value: 0})
        const changes = []
        item.changed.connect(function(value) { changes.push(value) })
        item.forceActiveFocus()
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        keyClick(Qt.Key_Down)
        compare(item.highlightedIndex, 2)
        item.loading = true
        keyClick(Qt.Key_Return)
        compare(item.value, 0)
        compare(changes, [])
        item.popup.close()
    }

    function test_multiKeyboard() {
        const item = createTemporaryObject(picker, root, {multiple: true, value: [0]})
        item.forceActiveFocus()
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        compare(item.value, [0, 2])
        verify(item.popup.visible)
        keyClick(Qt.Key_Space)
        compare(item.value, [0])
        keyClick(Qt.Key_Escape)
        tryCompare(item.popup, "visible", false)
    }

    function test_lateSelection() {
        let remote
        let children
        const item = picker.createObject(root, {remote: true})
        const branch = tree.createObject(root, {lazy: true, data: [{value: 1, label: "A"}]})
        item.remoteMethod = function() { return {then: function(done) { remote = done }} }
        branch.load = function(node, done) { children = done }
        item.requestRemote()
        verify(branch.loadNode(1))
        item.destroy()
        branch.destroy()
        wait(0)
        remote([])
        children([])
    }

    function test_suggestionLifetime() {
        let reply
        const item = autoBox.createObject(root, {debounce: 1000, triggerOnFocus: false})
        item.fetchSuggestions = function(text, done) { reply = done }
        item.getData("a")
        item.text = "ab"
        item.close()
        reply(["Old"])
        verify(!item.loading)
        compare(item.suggestions.length, 0)
        item.getData()
        reply(["First"])
        reply(["Second"])
        compare(item.suggestions[0].label, "First")
        item.getData()
        item.destroy()
        wait(0)
        reply(["Late"])
    }

    function test_searchFocus() {
        const item = createTemporaryObject(picker, root, {filterable: true, value: 0})
        item.forceActiveFocus()
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        const input = findChild(item.popup.contentItem, "selectSearchInput")
        tryCompare(input, "activeFocus", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        compare(item.value, 2)
        tryCompare(item.popup, "visible", false)
        verify(item.activeFocus)
    }

    function test_optionRefresh() {
        const item = createTemporaryObject(picker, root, {value: 0})
        const values = []
        item.valueChanged.connect(function() { values.push(item.value) })
        item.model = [{id: 2, label: "Two"}, {id: 0, label: "Zero"}]
        compare(values, [])
        compare(item.currentIndex, 1)
        compare(item.currentText, "Zero")
        item.currentIndex = 0
        compare(item.value, 2)
        item.model = [{id: 2, label: "Deux"}]
        compare(item.currentText, "Deux")
        compare(values, [2])
    }

    function test_keyboardPrefix() {
        const item = createTemporaryObject(picker, root, {value: 0, model: [
            {id: 0, label: "Alpha"}, {id: 1, label: "Alpine", disabled: true}, {id: 2, label: "Alto"}]})
        const changes = []
        item.changed.connect(function(value) { changes.push(value) })
        item.forceActiveFocus()
        keyClick(Qt.Key_A)
        compare(item.value, 2)
        keyClick(Qt.Key_A)
        compare(item.value, 0)
        item.filterable = true
        keyClick(Qt.Key_Down)
        compare(item.currentText, "Alto")
        compare(changes, [2, 0, 2])
    }

    function test_disabledPopup() {
        const item = createTemporaryObject(picker, root, {value: 0, wheelEnabled: true})
        item.forceActiveFocus()
        keyClick(Qt.Key_B)
        compare(item.value, 0)
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(item.popup, "visible", false)
        compare(item.value, 2)
        item.loading = true
        mouseWheel(item, 32, 16, 0, 120)
        compare(item.value, 2)
        item.loading = false
        mouseWheel(item, 32, 16, 0, 120)
        compare(item.value, 0)
    }

    function test_remoteBinding() {
        const item = createTemporaryObject(picker, root, {remote: true})
        let finish
        item.remoteMethod = function() { return new Promise(function(done) { finish = done }) }
        item.loading = Qt.binding(function() { return item.busy })
        item.loadingChanged.connect(function() {
            if (!item.loading && item.remote) {
                item.remote = false
                item.model = [{id: 5, label: "Local"}]
            }
        })
        item.requestRemote()
        verify(item.loading)
        finish([{id: 8, label: "Old"}])
        tryCompare(item, "loading", false)
        compare(item.model[0].id, 5)
        item.busy = true
        verify(item.loading)
    }

    function test_liveModel() {
        const rows = createTemporaryObject(options, root)
        const item = createTemporaryObject(picker, root, {model: rows, value: 2, valueRole: "key"})
        const values = []
        item.valueChanged.connect(function() { values.push(item.value) })
        rows.move(2, 0, 1)
        compare(item.currentIndex, 2)
        rows.insert(0, {key: 4, label: "Four"})
        compare(item.currentIndex, 3)
        rows.remove(1)
        compare(item.currentIndex, 2)
        rows.clear()
        compare(item.currentIndex, -1)
        rows.append({key: 2, label: "New"})
        compare(item.currentIndex, 0)
        compare(item.currentText, "New")
        compare(values, [])
    }

    function test_dataSources() {
        let resolve
        const pickerItem = createTemporaryObject(picker, root, {remote: true})
        pickerItem.remoteMethod = function() { return new Promise(function(done) { resolve = done }) }
        pickerItem.requestRemote()
        verify(pickerItem.loading)
        pickerItem.remote = false
        resolve([{id: 4, label: "Stale"}])
        wait(0)
        compare(pickerItem.count, 3)
        verify(!pickerItem.loading)
        const item = createTemporaryObject(autoBox, root)
        item.fetchSuggestions = function(query, done) { resolve = done }
        item.getData("remote")
        item.fetchSuggestions = [{label: "Local"}]
        resolve([{label: "Stale"}])
        verify(item.choose(0))
        compare(item.text, "Local")
    }

    function test_linkedReset() {
        const item = createTemporaryObject(schema, root, {
            model: {region: "A", city: "A1"},
            schema: [{prop: "region", type: "select", options: ["A", "B"]},
                {prop: "city", type: "select", options: function(record) {
                    return record && record.region === "A" ? ["A1", "A2"] : ["B1", "B2"]
                }}],
            linkFields: function(prop, value) { return {city: value + "1"} }
        })
        const region = item.editorFor("region")
        const city = item.editorFor("city")
        verify(region.selectValue("B"))
        compare(city.currentText, "B1")
        item.resetFields()
        compare(item.model.city, "A1")
        compare(city.currentText, "A1")
        compare(city.model, ["A1", "A2"])
        item.model = null
        compare(region.currentIndex, -1)
        compare(city.currentIndex, -1)
    }

    function test_parentRecord() {
        const item = createTemporaryObject(schema, root)
        item.model = Qt.binding(function() { return item.record })
        const choice = item.editorFor("mode")
        const date = item.editorFor("date")
        verify(choice.selectValue("b"))
        verify(date.commitDate("2026-12-02"))
        item.record = {mode: "a", date: "2026-12-03"}
        compare(choice.currentText, "Alpha")
        compare(date.value, "2026-12-03")
        verify(choice.selectValue("b"))
        item.resetFields()
        compare(item.model.mode, "a")
        const card = createTemporaryObject(setting, root)
        card.value = Qt.binding(function() { return card.external })
        verify(card.editor.selectValue("small"))
        card.external = "small"
        card.external = "big"
        compare(card.editor.currentText, "Large")
    }

    function test_liveRoles() {
        const rows = createTemporaryObject(options, root)
        const item = createTemporaryObject(picker, root, {model: rows, value: 3, valueRole: "key"})
        rows.setProperty(2, "key", 4)
        compare(item.currentIndex, -1)
        rows.setProperty(0, "key", 3)
        compare(item.currentIndex, 0)
        compare(item.currentText, "One")
        item.forceActiveFocus()
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        const list = findChild(item.popup.contentItem, "selectOptionList")
        const disabled = list.itemAtIndex(1)
        verify(!disabled.enabled)
        mouseClick(disabled)
        compare(item.value, 3)
        keyClick(Qt.Key_Down)
        compare(item.highlightedIndex, 2)
        rows.setProperty(2, "disabled", true)
        keyClick(Qt.Key_Return)
        compare(item.value, 3)
        item.popup.close()
    }

    function test_popupPosition() {
        const options = []
        for (let index = 0; index < 36; ++index)
            options.push({id: index, label: "Option " + index})
        const item = createTemporaryObject(picker, root, {model: options, value: 3})
        const list = findChild(item.popup, "selectOptionList")
        mouseClick(item)
        tryCompare(item.popup, "opened", true)
        tryCompare(list, "contentY", list.originY)
        mouseClick(list.itemAtIndex(0))
        compare(item.value, 0)
        tryCompare(item.popup, "visible", false)
        item.value = 35
        mouseClick(item)
        tryCompare(item.popup, "opened", true)
        tryVerify(function() { return !!list.itemAtIndex(35) })
        const last = list.itemAtIndex(35)
        const y = last.mapToItem(list, 0, 0).y
        verify(y >= 0 && y + last.height <= list.height + 1)
        item.popup.close()
    }

    function test_schemaReset() {
        const item = createTemporaryObject(schema, root, {model: {mode: "a", date: "2025-11-01"}})
        const choice = item.editorFor("mode")
        const date = item.editorFor("date")
        tryCompare(choice, "currentText", "Alpha")
        verify(choice.selectValue("b"))
        compare(item.model.mode, "b")
        verify(date.commitDate("2025-11-02"))
        item.resetFields()
        compare(item.model.mode, "a")
        compare(choice.currentText, "Alpha")
        compare(date.value, "2025-11-01")
        item.model = {mode: "b", date: "2025-11-03"}
        compare(choice.currentText, "Beta")
        compare(date.value, "2025-11-03")
        verify(item.edit("mode", "a"))
        item.resetFields("mode")
        compare(item.model.mode, "b")
        compare(choice.currentText, "Beta")
        item.model = {}
        compare(choice.currentIndex, -1)
        compare(date.value, "")
    }

    width: 640
    height: 480
    visible: true
    when: windowShown
    name: "SelectionRegressions"

    Component {
        id: calendarPart

        ECalendar {
            month: 11
            year: 2026
            controllerType: "select"
        }
    }
    Component {
        id: segments

        ESegmented {}
    }
    Component {
        id: tree

        ETreeSelect {}
    }
    Component {
        id: autoBox

        EAutocomplete {}
    }
    Component {
        id: time

        ETimeSelect {}
    }
    Component {
        id: setting

        ESettingCard {
            property string external: "big"

            editorType: "select"
            options: [{label: "Large", value: "big"}, {label: "Small", value: "small"}]
        }
    }
    Component {
        id: schema

        ESchemaForm {
            property var record: ({mode: "a", date: "2026-12-01"})

            width: 360
            schema: [{prop: "date", type: "date"}, {prop: "mode", type: "select",
                options: [{label: "Alpha", value: "a"}, {label: "Beta", value: "b"}]}]
        }
    }
    Component {
        id: bound

        ESelect {
            property int position: 1

            currentIndex: position
            model: ["One", "Two", "Three"]
        }
    }
    Component {
        id: options

        ListModel {
            ListElement {
                key: 1
                label: "One"
                disabled: false
            }
            ListElement {
                key: 2
                label: "Two"
                disabled: true
            }
            ListElement {
                key: 3
                label: "Three"
                disabled: false
            }
        }
    }
    Component {
        id: picker

        ESelect {
            property bool busy: false

            valueRole: "id"
            textRole: "label"
            model: [{id: 0, label: "A"}, {id: 1, label: "B", disabled: true}, {id: 2, label: "C"}]
        }
    }
}
