import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_text() {
        const label = createTemporaryObject(heading, root)
        const width = label.implicitWidth
        label.gradientColors = ["#d42646", "#2048d5"]
        tryCompare(label, "color", Qt.rgba(0, 0, 0, 0))
        compare(label.implicitWidth, width)
        label.gradientColors = []
        tryCompare(label, "color", Qt.rgba(0, 0, 0, 1))
    }

    function test_number() {
        const stat = createTemporaryObject(number, root, {value: 100, duration: 120})
        compare(stat.displayValue, "100")
        stat.animated = true
        verify(stat.animating)
        tryCompare(stat, "animating", false, 1000)
        compare(stat.displayNumber, 100)
        stat.value = -50
        tryCompare(stat, "animating", false, 1000)
        compare(stat.displayNumber, -50)
        stat.duration = 0
        stat.value = 90
        verify(!stat.animating)
        compare(stat.displayNumber, 90)
    }

    function test_arc() {
        const group = createTemporaryObject(actions, root, {x: 200, y: 200})
        verify(group.toggle())
        const first = findChild(group, "firstAction")
        const last = findChild(group, "lastAction")
        wait(40)
        let pt = first.mapToItem(group, first.width / 2, first.height / 2)
        compare(Math.round(pt.x), -72)
        compare(Math.round(pt.y), 24)
        pt = last.mapToItem(group, last.width / 2, last.height / 2)
        compare(Math.round(pt.x), 24)
        compare(Math.round(pt.y), -72)
        group.arc = false
        wait(40)
        compare(Math.round(first.x), 0)
        verify(last.y > first.y)
        group.arc = true
        wait(40)
        pt = first.mapToItem(group, first.width / 2, first.height / 2)
        compare(Math.round(pt.x), -72)
    }

    function test_color() {
        const picker = createTemporaryObject(gradient, root, {value: "#112233", gradientEnabled: true})
        verify(!picker.setGradient([], 90))
        verify(!picker.setGradient([{position: 0, color: "bad!"}, {position: 1, color: "#abc"}], 45))
        verify(!picker.setStop(0, 1.2, "#ffaa00"))
        verify(!picker.removeStop(0))
        verify(picker.setGradient([{position: 1, color: "#123456"}, {position: 0, color: "#abcdef"}], -20))
        compare(picker.gradientAngle, 340)
        compare(picker.gradientStops[0].color, "#abcdef")
        picker.show()
        tryCompare(picker.popup, "opened", true)
        verify(picker.setStop(2, 0.5, "#cc3322"))
        compare(picker.currentStop, 1)
        compare(picker.gradientStops.length, 3)
        verify(picker.cancel())
        tryCompare(picker.popup, "visible", false)
        compare(picker.gradientStops.length, 2)
        picker.show()
        tryCompare(picker.popup, "opened", true)
        verify(picker.setStop(2, 0.5, "#cc3322"))
        verify(picker.confirm())
        tryCompare(picker.popup, "visible", false)
        compare(picker.gradientStops.length, 3)
        compare(picker.value, "#112233")
        picker.gradientEnabled = false
        compare(picker.value, "#112233")
    }

    width: 800
    height: 600
    visible: true
    when: windowShown
    name: "StyleExtensions"

    Component {
        id: number

        EStatistic {}
    }
    Component {
        id: heading

        EText {
            text: "Hello"
            color: "black"
            font.pixelSize: 32
        }
    }
    Component {
        id: gradient

        EColorPicker {}
    }
    Component {
        id: actions

        EFloatButtonGroup {
            arc: true
            trigger: "click"

            EFloatButton { objectName: "firstAction" }
            EFloatButton { objectName: "lastAction" }
        }
    }
}
