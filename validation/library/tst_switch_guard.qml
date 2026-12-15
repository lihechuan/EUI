import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function test_mapping_data() {
        return [{tag: "on", checked: true}, {tag: "off", checked: false}]
    }

    function test_followUpRequest_data() {
        return [{tag: "sync", asyncFirst: false}, {tag: "async", asyncFirst: true}]
    }

    function test_failedGuard_data() {
        return ["throw", "reject", "subscribe"].map(function(mode) {
            return {tag: mode, mode: mode}
        })
    }

    function test_externalChange_data() {
        return ["value", "checked", "activeValue", "inactiveValue"].map(function(key) {
            return {tag: key, key: key}
        })
    }

    function test_manualLoading() {
        const item = createTemporaryObject(switchComponent, testCase)
        item.loading = true
        item.beforeChange = function() { return true }
        verify(item.loading)
        verify(!item.requestChange(true))
        compare(item.value, false)
    }

    function test_modelDuringPress() {
        const item = createTemporaryObject(switchComponent, testCase)
        mousePress(item)
        item.checked = true
        compare(item.value, true)
        mouseRelease(item)
        compare(item.value, true)
        compare(item.checked, true)
        mouseClick(item)
        compare(item.value, false)
    }

    function test_whileInstalling() {
        const item = createTemporaryObject(switchComponent, testCase)
        item.beforeChange = function() {
            item.beforeChange = null
            return {then: function() {}}
        }
        mouseClick(item)
        compare(item.value, false)
        verify(!item.loading)
        mouseClick(item)
        compare(item.value, true)
    }

    function test_reentrantGuard() {
        const item = createTemporaryObject(switchComponent, testCase)
        let finish
        item.beforeChange = function() {
            item.value = true
            item.value = false
            return {then: function(done) { finish = done }}
        }
        mouseClick(item)
        if (finish)
            finish(true)
        compare(item.value, false)
        verify(!item.loading)
    }

    function test_lateCompletion() {
        const item = createTemporaryObject(switchComponent, testCase)
        let resolve
        item.beforeChange = function() {
            return {then: function(done) { resolve = done }}
        }
        verify(item.requestChange(true))
        resolve(false)
        verify(!item.loading)
        resolve(true)
        compare(item.checked, false)
        compare(item.value, false)
    }

    function test_valueBinding() {
        const item = createTemporaryObject(boundSwitch, testCase)
        item.modelValue = "on"
        compare(item.checked, true)
        wait(0)
        item.modelValue = "off"
        compare(item.checked, false)
        mouseClick(item)
        compare(item.value, "on")
        item.modelValue = "on"
        item.modelValue = "off"
        compare(item.value, "off")
        compare(item.checked, false)
    }

    function test_boundGuard() {
        const item = createTemporaryObject(boundSwitch, testCase)
        let finish
        item.beforeChange = function() {
            return {then: function(done) { finish = done }}
        }
        mouseClick(item)
        finish(true)
        compare(item.value, "on")
        item.busy = true
        verify(item.loading)
        item.busy = false
        item.modelValue = "on"
        item.modelValue = "off"
        compare(item.value, "off")
        compare(item.checked, false)
    }

    function test_asyncPromise() {
        const item = createTemporaryObject(switchComponent, testCase)
        item.beforeChange = function() { return Promise.reject("denied") }
        mouseClick(item)
        tryCompare(item, "rejections", 1)
        verify(!item.loading)
        compare(item.value, false)
        item.beforeChange = function() { return Promise.resolve(true) }
        mouseClick(item)
        tryCompare(item, "value", true)
        verify(!item.loading)
    }

    function test_initialValue() {
        const item = createTemporaryObject(switchComponent, testCase,
            {value: "start", inactiveValue: "stop", activeValue: "start"})
        compare(item.checked, true)
        compare(item.value, "start")
        const active = {key: 1}
        item.activeValue = active
        verify(item.value === active)
        item.inactiveValue = null
        mouseClick(item)
        compare(item.value, null)
        mouseClick(item)
        verify(item.value === active)
    }

    function test_cancelledRequest() {
        const item = createTemporaryObject(switchComponent, testCase)
        let resolve
        item.beforeChange = function() {
            return {then: function(done) { resolve = done }}
        }
        mouseClick(item)
        verify(item.loading)
        item.loading = false
        const old = resolve
        mouseClick(item)
        verify(item.loading)
        old(true)
        verify(item.loading)
        compare(item.value, false)
        resolve(true)
        compare(item.value, true)
        verify(!item.loading)
    }

    function test_checkedBinding() {
        const item = createTemporaryObject(checkedSwitch, testCase)
        item.beforeChange = function() { return false }
        mouseClick(item)
        compare(item.checked, false)
        item.selected = true
        tryCompare(item, "value", true)
        item.beforeChange = function() { return Promise.resolve(true) }
        mouseClick(item)
        tryCompare(item, "value", false)
        item.selected = false
        item.selected = true
        tryCompare(item, "value", true)
    }

    function test_replacedGuard() {
        const item = createTemporaryObject(switchComponent, testCase)
        let resolve
        let reject
        item.beforeChange = function() {
            return {then: function(done, fail) {
                resolve = done
                reject = fail
            }}
        }
        mouseClick(item)
        verify(item.loading)
        item.beforeChange = function() { return true }
        verify(!item.loading)
        resolve(true)
        reject("obsolete")
        compare(item.rejections, 0)
        compare(item.value, false)
        mouseClick(item)
        compare(item.value, true)
    }

    function test_followUpRequest(data) {
        const item = createTemporaryObject(switchComponent, testCase)
        let finish
        item.beforeChange = function() {
            if (!item.value && !data.asyncFirst)
                return true
            return {then: function(done) { finish = done }}
        }
        item.valueChanged.connect(function() {
            if (item.value)
                item.requestChange(false)
        })
        mouseClick(item)
        if (data.asyncFirst)
            finish(true)
        verify(item.loading)
        compare(item.value, true)
        finish(true)
        compare(item.value, false)
        verify(!item.loading)
    }

    function test_mapping(data) {
        const item = createTemporaryObject(switchComponent, testCase, {value: data.checked})
        let changes = 0
        item.valueChanged.connect(function() { ++changes })
        item.activeValue = "enabled"
        item.inactiveValue = "disabled"
        compare(item.checked, data.checked)
        compare(item.value, data.checked ? "enabled" : "disabled")
        compare(changes, 1)
        mouseClick(item)
        compare(item.checked, !data.checked)
        compare(item.value, data.checked ? "disabled" : "enabled")
        compare(changes, 2)
    }

    function test_pendingInput() {
        const item = createTemporaryObject(switchComponent, testCase)
        let calls = 0
        let finish
        item.beforeChange = function() {
            ++calls
            return {then: function(done) { finish = done }}
        }
        mouseClick(item)
        mouseClick(item)
        item.forceActiveFocus()
        keyClick(Qt.Key_Space)
        mouseDrag(item, 3, item.height / 2, item.width - 6, 0)
        compare(calls, 1)
        verify(item.loading)
        compare(item.checked, false)
        compare(item.value, false)
        finish(true)
        verify(!item.loading)
        compare(item.value, true)
    }

    function test_failedGuard(data) {
        const item = createTemporaryObject(switchComponent, testCase)
        let resolve
        item.beforeChange = function() {
            if (data.mode === "throw")
                throw new Error("denied")
            return {then: function(done, fail) {
                resolve = done
                if (data.mode === "subscribe")
                    throw new Error("denied")
                fail("denied")
            }}
        }
        mouseClick(item)
        compare(item.rejections, 1)
        verify(!item.loading)
        if (resolve)
            resolve(true)
        compare(item.value, false)
        compare(item.checked, false)
        item.beforeChange = null
        mouseClick(item)
        compare(item.value, true)
    }

    function test_externalChange(data) {
        const item = createTemporaryObject(switchComponent, testCase)
        let resolve
        let reject
        item.beforeChange = function() {
            return {then: function(done, fail) {
                resolve = done
                reject = fail
            }}
        }
        mouseClick(item)
        verify(item.loading)
        const changed = data.key === "value" || data.key === "checked"
        item[data.key] = changed ? true : "new"
        verify(!item.loading)
        resolve(!changed)
        reject("obsolete")
        compare(item.rejections, 0)
        compare(item.checked, changed)
        tryCompare(item, "value", data.key === "inactiveValue" ? "new" : changed)
    }

    height: 80
    width: 160
    visible: true
    when: windowShown
    name: "SwitchGuard"

    Component {
        id: switchComponent

        ESwitch {
            property int rejections: 0

            duration: 0
            value: false

            onChangeRejected: ++rejections
        }
    }
    Component {
        id: checkedSwitch

        ESwitch {
            property bool selected: false

            duration: 0
            checked: selected
        }
    }
    Component {
        id: boundSwitch

        ESwitch {
            property bool busy: false
            property string modelValue: "off"

            duration: 0
            loading: busy
            activeValue: "on"
            value: modelValue
            inactiveValue: "off"
        }
    }
}
