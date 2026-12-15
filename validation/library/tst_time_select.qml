import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function test_input_data() {
        return [
            {tag: "valid", valid: true, enter: true},
            {tag: "invalid", valid: false, enter: true},
            {tag: "invalid-empty", valid: false, enter: true, empty: true},
            {tag: "focus", valid: true, enter: false},
            {tag: "invalid-focus", valid: false, enter: false},
            {tag: "repeat", valid: true, enter: true, repeat: true}
        ]
    }

    function test_input(data) {
        const initial = data.empty ? "" : "08:30"
        const item = createTemporaryObject(timeSelect, testCase, {value: initial})
        const editor = findChild(item, "timeSelectEditor")
        let changes = 0
        let values = 0
        item.changed.connect(function() { ++changes })
        item.valueChanged.connect(function() { ++values })
        editor.forceActiveFocus()
        tryCompare(editor, "activeFocus", true)
        editor.selectAll()
        keyClick(Qt.Key_0)
        keyClick(Qt.Key_9)
        keyClick(Qt.Key_Colon)
        keyClick(data.valid ? Qt.Key_0 : Qt.Key_1)
        keyClick(data.valid ? Qt.Key_0 : Qt.Key_5)
        compare(editor.text, data.valid ? "09:00" : "09:15")
        if (data.enter)
            keyClick(Qt.Key_Return)
        if (data.repeat)
            keyClick(Qt.Key_Return)
        other.forceActiveFocus()
        tryCompare(editor, "activeFocus", false)
        compare(item.count, 5)
        compare(item.value, data.valid ? "09:00" : initial)
        compare(editor.text, data.valid ? "09:00" : initial)
        compare(changes, data.valid ? 1 : 0)
        compare(values, data.valid ? 1 : 0)
    }

    width: 480
    height: 150
    visible: true
    when: windowShown
    name: "TimeSelectInput"

    Item {
        id: other
    }
    Component {
        id: timeSelect

        ETimeSelect {
            step: 30
            end: "10:00"
            editable: true
            start: "08:00"
        }
    }
}
