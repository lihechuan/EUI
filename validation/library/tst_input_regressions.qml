import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function test_readOnlySpinBox_data() {
        return [{tag: "both"}, {tag: "right"}]
    }

    function clickClear(input) {
        mouseClick(input, input.width - 21, input.height / 2)
    }

    function test_readOnlyInput() {
        const input = createTemporaryObject(inputComponent, testCase)
        let clears = 0
        input.cleared.connect(function() { ++clears })
        clickClear(input)
        compare(input.text, "Read")
        compare(clears, 0)
        input.readOnly = false
        clickClear(input)
        compare(input.text, "")
        compare(clears, 1)
    }

    function test_pickerClear() {
        const date = createTemporaryObject(dateComponent, testCase)
        verify(date.readOnly && date.text.length > 0)
        clickClear(date)
        compare(date.value, "")
        const picker = createTemporaryObject(selectComponent, testCase)
        verify(picker.readOnly && picker.text.length > 0)
        clickClear(picker)
        compare(picker.value, undefined)
    }

    function test_readOnlyWhilePressed() {
        const spin = createTemporaryObject(spinComponent, testCase, {readOnly: false})
        mousePress(spin.up.indicator, 12, 12)
        verify(spin.up.pressed)
        spin.readOnly = true
        wait(580)
        mouseRelease(spin.up.indicator, 12, 12)
        verify(!spin.up.pressed)
        compare(spin.numberValue, 20)
        spin.readOnly = false
        mouseClick(spin.up.indicator, 12, 12)
        compare(spin.numberValue, 21)
    }

    function test_unicode() {
        const input = createTemporaryObject(inputComponent, testCase, {readOnly: false})
        const area = createTemporaryObject(areaComponent, testCase)
        for (const field of [input, area]) {
            field.text = "A😀文😀"
            compare(field.wordCount, 4)
            field.maximumLength = 3
            compare(field.text, "A😀")
            compare(field.wordCount, 2)
            field.maximumLength = 2
            compare(field.text, "A")
            field.text = "A😀B"
            compare(field.text, "A")
            field.clear()
            field.insert(0, "A😀B")
            compare(field.text, "A")
            field.text = "😀"
            compare(field.wordCount, 1)
        }
        input.text = "Z"
        input.insert(0, "😀")
        compare(input.text, "Z")
    }

    function test_readOnlySpinBox(data) {
        const spin = createTemporaryObject(spinComponent, testCase, {controlsPosition: data.tag})
        let changes = 0
        spin.businessValueModified.connect(function() { ++changes })
        spin.forceActiveFocus()
        for (const indicator of [spin.up.indicator, spin.down.indicator]) {
            mouseClick(indicator, indicator.width / 2, indicator.height / 2)
            compare(spin.value, 20)
        }
        spin.wheelEnabled = true
        mouseWheel(spin, 70, 16, 0, 120)
        keyClick(Qt.Key_Down)
        compare(spin.numberValue, 20)
        spin.numberValue = 42
        spin.readOnly = false
        spin.readOnly = true
        mouseWheel(spin, 70, 16, 0, -120)
        compare(spin.value, 42)
        compare(changes, 0)
        spin.readOnly = false
        mouseWheel(spin, 70, 16, 0, 120)
        compare(spin.value, 43)
        mouseClick(spin.down.indicator, 12, 6)
        compare(spin.value, 42)
        compare(changes, 2)
    }

    width: 360
    height: 240
    visible: true
    when: windowShown
    name: "InputRegressions"

    Component {
        id: spinComponent

        ESpinBox {
            value: 20
            width: 160
            editable: true
            readOnly: true
        }
    }
    Component {
        id: inputComponent

        EInput {
            width: 240
            text: "Read"
            readOnly: true
            clearable: true
        }
    }
    Component {
        id: areaComponent

        ETextArea {
            width: 240
        }
    }
    Component {
        id: dateComponent

        EDatePicker {
            width: 240
            value: "2026-12-01"
        }
    }
    Component {
        id: selectComponent

        EMultiColumnSelect {
            value: 1
            width: 240
            clearable: true
            rows: [{id: 1, label: "A"}]
        }
    }
}
