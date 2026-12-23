import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_resize() {
        const box = createTemporaryObject(resizable, root)
        verify(box.resizeTo(0, 250))
        compare(box.width, box.minimumWidth)
        compare(box.height, 200)
        verify(!box.resizeTo(NaN, 1))
        box.maximumHeight = 1
        verify(!box.resizeTo(5, 4))
    }

    function test_drag() {
        const box = createTemporaryObject(drag, root)
        verify(box.moveTo(-1, 500))
        compare(box.x, 0)
        compare(box.y, root.height - box.height)
        verify(!box.moveTo(0, NaN))
        box.vertical = false
        verify(box.moveTo(20, 1))
        compare(box.y, root.height - box.height)
        box.enabled = false
        verify(!box.moveTo(5, 5))
    }

    function test_busy() {
        const line = createTemporaryObject(progress, root)
        verify(!line.visible)
        line.start()
        line.start()
        compare(line.pendingCount, 2)
        verify(line.fail())
        verify(line.failed)
        verify(line.visible)
        verify(line.finish())
        verify(!line.finish())
        compare(line.value, 1)
        tryCompare(line, "visible", false, 1000)
        line.start()
        verify(!line.failed)
        line.reset()
        compare(line.pendingCount, 0)
    }

    function test_overflow() {
        const list = createTemporaryObject(tags, root)
        tryCompare(list, "visibleCount", 2)
        compare(list.hiddenItems[0], "delta")
        list.collapseStart = true
        compare(list.hiddenItems[0], "alpha")
        list.width = 12
        tryCompare(list, "visibleCount", 0)
        list.maxVisible = -1
        list.width = 450
        tryCompare(list, "visibleCount", 3)
        verify(list.remove(1))
        compare(list.visibleCount, 2)
        verify(!list.remove(-1))
        verify(!list.remove(1.5))
    }

    function test_values() {
        const k = createTemporaryObject(keys, root)
        compare(k.keys.join(","), "Ctrl,Shift,+")
        k.macOS = true
        compare(k.keys[0], "⌘")
        const msg = createTemporaryObject(notice, root)
        verify(!msg.overflowing)
        msg.width = 20
        tryVerify(function() { return msg.running })
        msg.paused = true
        verify(!msg.running)
        const time = createTemporaryObject(relative, root)
        compare(time.display(null, 90000), "")
        verify(time.display(0, 120000).indexOf("2") >= 0)
        verify(time.display(0, 600000) !== time.display(600000, 0))
    }

    function test_sharedTime() {
        const first = createTemporaryObject(relative, root, {timestamp: 0})
        const second = createTemporaryObject(relative, root, {timestamp: 60000})
        const fixed = createTemporaryObject(relative, root, {timestamp: 0, referenceTime: 120000})
        try {
            RelativeClock.now = 180000
            compare(first.text, first.display(0, 180000))
            compare(second.text, second.display(60000, 180000))
            compare(fixed.text, fixed.display(0, 120000))
            RelativeClock.now = 240000
            compare(first.text, first.display(0, 240000))
            compare(second.text, second.display(60000, 240000))
            compare(fixed.text, fixed.display(0, 120000))
            fixed.referenceTime = null
            compare(fixed.text, first.text)
        } finally {
            RelativeClock.now = Date.now()
        }
    }

    width: 640
    height: 480
    visible: true
    when: windowShown
    name: "LayoutExtras"

    Component {
        id: tags

        ETagGroup {
            maxVisible: 2
            items: ["alpha", "beta", "delta"]
        }
    }
    Component {
        id: drag

        EDragMove {}
    }
    Component {
        id: resizable

        EResizeBox {
            maximumHeight: 200
        }
    }
    Component {
        id: keys

        EKbd {
            macOS: false
            sequence: "Ctrl+Shift++"
        }
    }
    Component {
        id: progress

        ELoadingBar {}
    }
    Component {
        id: notice

        EMarquee {
            text: "abcdefghijklmnopqrstuvwxyz"
        }
    }
    Component {
        id: relative

        ERelativeTime {}
    }
}
