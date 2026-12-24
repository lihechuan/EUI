import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function test_reopenContent_data() {
        return test_popupDelays_data()
    }

    function test_cancelPress_data() {
        return [{tag: "mouse"}, {tag: "space"}]
    }

    function test_popupDelays_data() {
        return [{tag: "drawer", component: drawer}, {tag: "dialog", component: dialog}]
    }

    function test_nestedFocus_data() {
        return [{tag: "drawer", bottom: dialog, top: drawer}, {tag: "dialog", bottom: drawer, top: dialog}]
    }

    function test_cancelBinding() {
        const item = createTemporaryObject(button, testCase)
        item.enabledChanged.connect(function() {
            if (!item.enabled)
                item.allowed = false
        })
        mousePress(item)
        verify(item.pressed)
        item.loading = true
        mouseRelease(item)
        compare(item.enabled, item.allowed)
        verify(!item.pressed)
    }

    function test_dropdown() {
        const item = createTemporaryObject(dropdown, testCase)
        item.forceActiveFocus()
        keyClick(Qt.Key_Down)
        verify(!item.menu.visible)
        item.open()
        verify(!item.menu.visible)
        item.loading = false
        item.open()
        tryCompare(item.menu, "opened", true)
        item.model = []
        tryCompare(item.menu, "visible", false)
        item.model = ["Open"]
        item.open()
        tryCompare(item.menu, "opened", true)
        item.loading = true
        tryCompare(item.menu, "visible", false)
    }

    function test_popupDelays(data) {
        const item = createTemporaryObject(data.component, testCase, {openDelay: 40})
        verify(item.open())
        item.enabled = false
        item.enabled = true
        wait(90)
        verify(!item.visible)
        item.openDelay = 0
        verify(item.open())
        tryCompare(item, "opened", true)
        let calls = 0
        item.beforeClose = function() {
            ++calls
            return true
        }
        item.closeDelay = 80
        verify(item.close())
        verify(!item.handleClose())
        verify(!item.requestClose())
        compare(calls, 1)
        verify(item.open())
        wait(130)
        verify(item.visible)
        item.closeDelay = 0
        verify(item.close())
        verify(!item.close())
        tryCompare(item, "visible", false)
        compare(calls, 2)
    }

    function test_cancelPress(data) {
        const item = createTemporaryObject(button, testCase)
        let clicks = 0
        item.clicked.connect(function() { ++clicks })
        const keyboard = data.tag === "space"
        for (const fast of [true, false]) {
            item.forceActiveFocus()
            if (keyboard)
                keyPress(Qt.Key_Space)
            else
                mousePress(item)
            verify(item.pressed)
            item.loading = true
            if (fast)
                item.loading = false
            if (keyboard)
                keyRelease(Qt.Key_Space)
            else
                mouseRelease(item)
            item.loading = false
            verify(!item.pressed && !item.down && !item.checked)
            compare(clicks, 0)
        }
        item.allowed = false
        verify(!item.enabled)
        item.allowed = true
        mouseClick(item)
        compare(clicks, 1)
    }

    function test_nestedFocus(data) {
        const trigger = createTemporaryObject(button, testCase)
        trigger.forceActiveFocus()
        const guard = function() { return true }
        const first = createTemporaryObject(data.bottom, testCase, {beforeClose: guard})
        const second = createTemporaryObject(data.top, testCase, {beforeClose: guard})
        verify(first.open())
        tryCompare(first, "opened", true)
        verify(second.open())
        tryCompare(second, "opened", true)
        keyClick(Qt.Key_Escape)
        tryCompare(second, "visible", false)
        verify(first.opened)
        tryCompare(first, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        tryCompare(first, "visible", false)
        tryCompare(trigger, "activeFocus", true)
    }

    function test_reopenContent(data) {
        const trigger = createTemporaryObject(button, testCase)
        trigger.forceActiveFocus()
        const item = createTemporaryObject(data.component, testCase, {
            reopenOnClose: true,
            destroyOnClose: true,
            contentComponent: button
        })
        verify(item.open())
        tryCompare(item, "opened", true)
        verify(item.loadedContent)
        item.loadedContent.text = "Edited"
        verify(item.close())
        tryVerify(function() { return !item.reopenOnClose && item.opened })
        verify(item.loadedContent)
        compare(item.loadedContent.text, "Save")
        verify(item.close())
        tryCompare(item, "visible", false)
        tryCompare(item, "loadedContent", null)
        tryCompare(trigger, "activeFocus", true)
    }

    function test_closeReplies() {
        const item = dialog.createObject(testCase, {closeDelay: 80})
        let rejections = 0
        item.closeRejected.connect(function() { ++rejections })
        item.beforeClose = function() { return {then: function() { throw new Error("Unavailable") }} }
        verify(item.open())
        tryCompare(item, "opened", true)
        verify(!item.requestClose())
        compare(rejections, 1)
        item.beforeClose = function(done) {
            done()
            return Promise.resolve(false)
        }
        verify(item.requestClose())
        wait(0)
        compare(rejections, 1)
        verify(!item.requestClose())
        tryCompare(item, "visible", false)
        let complete
        item.beforeClose = function(done) { complete = done }
        verify(item.open())
        tryCompare(item, "opened", true)
        verify(item.close())
        item.destroy()
        wait(0)
        complete()
    }

    width: 640
    height: 400
    visible: true
    when: windowShown
    name: "InteractionRegressions"

    Component {
        id: button

        EButton {
            property bool allowed: true

            text: "Save"
            checkable: true
            enabled: allowed
        }
    }
    Component {
        id: dropdown

        EDropdown {
            text: "Go"
            loading: true
            model: ["Open"]
        }
    }
    Component {
        id: dialog

        EDialog {
            property bool reopenOnClose: false

            onClosed: if (reopenOnClose) {
                reopenOnClose = false
                open()
            }
        }
    }
    Component {
        id: drawer

        EDrawer {
            property bool reopenOnClose: false

            onCloseAutoFocused: if (reopenOnClose) {
                reopenOnClose = false
                open()
            }
        }
    }
}
