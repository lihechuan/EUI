import EUI 1.0
import QtQuick 2.15
import QtTest 1.2
import QtQuick.Controls 2.15

TestCase {
    id: testCase

    function init_data() {
        return [
            {tag: "message", component: messages},
            {tag: "notification", component: notices}
        ]
    }

    function cardFor(queue, key) {
        const overlay = queue.Overlay.overlay
        for (let index = 0; index < overlay.children.length; ++index) {
            const item = overlay.children[index]
            if (item.manager === queue && item.entry.key === key)
                return item
        }
        return null
    }

    function test_openDuringClear(data) {
        const queue = createTemporaryObject(data.component, testCase)
        queue.open("Old")
        queue.open("Older")
        compare(queue.clear(), 2)
        const item = cardFor(queue, queue.open("New"))
        verify(item)
        tryCompare(queue, "count", 1)
        tryCompare(item, "y", queue.offset, 1200)
        compare(queue.clearing, false)
    }

    function test_unloadDuringOpen(data) {
        if (typeof failOnWarning === "function")
            failOnWarning(/.*(invalid context|QUnifiedTimer|TypeError:|ReferenceError:).*/)
        const loader = createTemporaryObject(queueLoader, testCase, {sourceComponent: data.component})
        loader.item.open("Temporary")
        loader.active = false
        wait(0)
        compare(loader.item, null)
    }

    function test_overlappingCloses(data) {
        const queue = createTemporaryObject(data.component, testCase)
        const first = queue.open("First")
        const second = queue.open("Second")
        const item = cardFor(queue, queue.open("Last"))
        verify(item)
        verify(queue.close(first))
        wait(100)
        verify(queue.close(second))
        tryCompare(queue, "count", 1)
        tryCompare(item, "y", queue.offset, 1200)
    }

    function test_reopenWhileClosing(data) {
        const queue = createTemporaryObject(data.component, testCase, {grouping: true})
        const options = {key: "busy", message: "Same"}
        const first = queue.open(options)
        verify(queue.close(first))
        const second = queue.open(options)
        verify(second && second !== first)
        tryCompare(queue, "count", 1)
        verify(queue.close(second))
        tryCompare(queue, "count", 0)
    }

    function test_clearDuplicateKeys(data) {
        const queue = createTemporaryObject(data.component, testCase)
        const first = queue.open({key: "busy", message: "First"})
        const second = queue.open({key: "busy", message: "Second"})
        compare(queue.clear(), 2)
        tryCompare(queue, "count", 0)
        verify(second && second !== first)
        compare(queue.open({key: "busy"}), first)
        verify(queue.close(first))
        tryCompare(queue, "count", 0)
    }

    function test_clickClosesCard(data) {
        if (typeof failOnWarning === "function")
            failOnWarning(/.*Injection of parameters.*deprecated.*/)
        const queue = createTemporaryObject(data.component, testCase)
        const clicks = []
        queue.clicked.connect(function(key) { clicks.push(key) })
        const key = queue.open({message: "Click to close", closeOnClick: true})
        const item = cardFor(queue, key)
        verify(item)
        wait(350)
        mouseClick(item, 7, item.height / 2)
        compare(clicks, [key])
        tryCompare(queue, "count", 0)
    }

    function test_sharedPlacement(data) {
        const loader = createTemporaryObject(queueLoader, testCase, {sourceComponent: data.component})
        const other = createTemporaryObject(data.component, testCase)
        loader.item.open("First")
        const item = cardFor(other, other.open("Second"))
        verify(item)
        compare(loader.item.clear(), 1)
        tryCompare(loader.item, "count", 0)
        tryCompare(item, "y", other.offset, 1200)
        loader.item.open("Third")
        const last = cardFor(other, other.open("Last"))
        verify(last)
        loader.active = false
        tryCompare(last, "y", item.y + item.height + 10, 1200)
    }

    function test_groupingPreservesCustomContent(data) {
        const queue = createTemporaryObject(data.component, testCase, {grouping: true})
        const first = queue.open({key: "same", message: "Same"})
        compare(queue.open({key: "same", message: "Same"}), first)
        const second = queue.open({key: "other", message: "Same", contentComponent: content})
        verify(second && second !== first)
        compare(queue.count, 2)
        verify(queue.close(first))
        tryCompare(queue, "count", 1)
        compare(queue.open({key: "new", message: "Same"}), "new")
        compare(queue.clear(), 2)
        tryCompare(queue, "count", 0)
    }

    function test_duplicateKeysKeepCallbacks(data) {
        const queue = createTemporaryObject(data.component, testCase)
        const events = []
        const first = queue.open({
            key: 7,
            message: "First",
            onClose: function(key) {
                events.push("first:" + key)
            }
        })
        const second = queue.open({
            key: "7",
            message: "Second",
            onClose: function(key) {
                events.push("second:" + key)
            }
        })
        compare(first, "7")
        compare(queue.count, 2)
        verify(queue.close(first))
        tryCompare(queue, "count", 1)
        compare(events, ["first:7"])
        verify(second && second !== first)
        verify(queue.close(second))
        tryCompare(queue, "count", 0)
        compare(events, ["first:7", "second:" + second])
    }

    function test_throwingCallbacksDoNotBlockQueue(data) {
        const queue = createTemporaryObject(data.component, testCase)
        const clicks = []
        const closed = []
        queue.closed.connect(function(key) { closed.push(key) })
        queue.clicked.connect(function(key) { clicks.push(key) })
        const fail = function() {
            throw new Error("callback test")
        }
        for (const key of ["a", "b", "c"])
            queue.open({key: key, message: key, onClose: fail, onClick: fail})
        ignoreWarning(/.*onClick failed.*callback test.*/)
        queue.notifyClick("a")
        compare(clicks, ["a"])
        for (let index = 0; index < 3; ++index)
            ignoreWarning(/.*onClose failed.*callback test.*/)
        compare(queue.clear(), 3)
        tryCompare(queue, "count", 0)
        compare(closed.sort(), ["a", "b", "c"])
    }

    width: 500
    height: 380
    visible: true
    when: windowShown
    name: "MessageQueue"

    Component {
        id: messages

        EMessage { duration: 0 }
    }
    Component {
        id: notices

        ENotification { duration: 0 }
    }
    Component {
        id: queueLoader

        Loader {}
    }
    Component {
        id: content

        Item {
            implicitWidth: 90
            implicitHeight: 25
        }
    }
}
