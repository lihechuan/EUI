import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function test_invalidModelRecovery() {
        const item = createTemporaryObject(subject, testCase)
        item.selection = null
        compare(item.value, [])
        item.selection = [2]
        compare(item.value, [2])
    }

    function test_preserveUnloadedKeys() {
        const item = createTemporaryObject(subject, testCase)
        item.selection = [1, 99, 2]
        verify(item.reorder(true, 0, 1))
        compare(item.value, [2, 99, 1])
        item.selection = [3]
        compare(item.value, [3])
    }

    function test_bindingAfterMove() {
        const item = createTemporaryObject(subject, testCase)
        verify(item.move([2], true))
        compare(item.value, [2])
        item.selection = [1, 3]
        compare(item.value, [1, 3])
        verify(item.reorder(true, 0, 1))
        compare(item.value, [3, 1])
        item.selection = [2]
        compare(item.value, [2])
    }

    function test_invalidRows() {
        const item = createTemporaryObject(subject, testCase)
        item.data = [null, {key: 1, label: "a"}, undefined, {key: "1", label: "b"}]
        verify(item.reorder(false, 0, 1))
        compare(item.data[1].key, "1")
        compare(item.data[3].key, 1)
        item.data = [{label: "missing"}, {key: 1}, {key: 1}, {key: "1"}]
        compare(item.effectiveData.length, 2)
    }

    function test_wrongPanelAndDisabled() {
        const item = createTemporaryObject(subject, testCase)
        const left = item.contentItem.children[0]
        const right = item.contentItem.children[2]
        item.value = [3]
        item.checkKey(1, true, true)
        item.checkKey(3, true, false)
        item.checkKey(4, true, false)
        item.checkKey(7, true, true)
        compare(left.checkedKeys, [])
        compare(right.checkedKeys, [])
    }

    function test_boundRows() {
        const item = createTemporaryObject(subject, testCase)
        const rows = [{key: 1, label: "a"}, {key: 2, label: "b"}]
        item.data = Qt.binding(function() {
            return item.selection.length ? rows.slice(0, 1) : rows
        })
        verify(item.reorder(false, 0, 1))
        compare(item.data[0].key, 2)
        item.selection = [1]
        compare(item.data.length, 1)
        compare(item.data[0].key, 1)
    }

    function test_modelRefresh() {
        const item = createTemporaryObject(subject, testCase)
        const left = item.contentItem.children[0]
        item.checkKey(1, true, false)
        item.checkKey(2, true, false)
        item.value = [1]
        compare(left.checkedKeys, [2])
        item.data = [{key: 2, label: "updated"}]
        compare(left.checkedKeys, [2])
        item.data = [{key: 2, label: "changed", disabled: true}]
        compare(left.checkedKeys, [])
    }

    function test_moveReportsKeys() {
        const item = createTemporaryObject(subject, testCase)
        let keys
        let changes = 0
        item.changed.connect(function() { ++changes })
        item.moved.connect(function(value, direction, items) { keys = items })
        item.value = [1]
        verify(item.move([1, 2, 2, 4, 9], true))
        compare(item.value, [1, 2])
        compare(keys, [2])
        verify(item.move([3, 2, 1, 2], false))
        compare(item.value, [])
        compare(keys, [2, 1])
        verify(item.move([4, 9], true))
        compare(keys, [2, 1])
        compare(changes, 2)
    }

    function test_filterThrows() {
        const item = createTemporaryObject(subject, testCase)
        const left = item.contentItem.children[0]
        const right = item.contentItem.children[2]
        item.value = [3, 4]
        item.filterMethod = function(query, row) {
            if (row.key === 1 || row.key === 4)
                throw new Error("bad row")
            return true
        }
        compare(left.filteredItems.map(function(row) { return row.key }), [2])
        compare(right.filteredItems.map(function(row) { return row.key }), [3])
        item.filterMethod = null
        compare(left.filteredItems.length, 2)
        compare(right.filteredItems.length, 2)
    }

    function test_bothPanelClicks() {
        if (typeof testCase.failOnWarning === "function")
            testCase.failOnWarning(/Injection of parameters into signal handlers/)
        const item = createTemporaryObject(subject, testCase)
        const left = item.contentItem.children[0]
        const buttons = item.contentItem.children[1].children
        const right = item.contentItem.children[2]
        const source = findChild(left, "transferList")
        const target = findChild(right, "transferList")
        tryVerify(function() { return source.itemAtIndex(0) !== null })
        mouseClick(source.itemAtIndex(0))
        compare(left.checkedKeys, [1])
        mouseClick(buttons[0])
        compare(item.value, [1])
        tryVerify(function() { return target.itemAtIndex(0) !== null })
        mouseClick(target.itemAtIndex(0))
        compare(right.checkedKeys, [1])
        mouseClick(buttons[1])
        compare(item.value, [])
        item.selection = [2]
        compare(item.value, [2])
    }

    width: 540
    height: 300
    visible: true
    when: windowShown
    name: "TransferModel"

    Component {
        id: subject

        ETransfer {
            property var selection: []

            value: selection
            reorderable: true
            data: [{key: 1, label: "A"}, {key: 2, label: "B"}, {key: 3, label: "C"},
                {key: 4, label: "D", disabled: true}]
        }
    }
}
