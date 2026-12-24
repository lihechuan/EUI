import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function test_highlight() {
        const item = createTemporaryObject(marks, testCase)
        compare(item.matchCount, 4)
        verify(item.renderedText.indexOf("<img") < 0)
        verify(item.renderedText.indexOf("&lt;") >= 0)
        item.caseSensitive = true
        compare(item.matchCount, 3)
        item.keywords = ["<img", "img"]
        compare(item.matchCount, 1)
        item.keywords = []
        compare(item.matchCount, 0)
    }

    function test_logs() {
        const log = createTemporaryObject(stream, testCase)
        log.append("first")
        log.follow = false
        log.append("network", "warning")
        log.append("NET", "error")
        log.append("ok")
        compare(log.entries.length, 3)
        compare(log.pendingCount, 3)
        log.filterText = "net"
        compare(log.filteredEntries.length, 2)
        log.level = "error"
        compare(log.filteredEntries[0].text, "NET")
        log.resume()
        compare(log.pendingCount, 0)
        log.clear()
        compare(log.entries.length, 0)
    }

    function test_booleanWidth() {
        const grid = createTemporaryObject(properties, testCase, {width: 560, height: 190})
        tryVerify(function() { return !!grid.contentItem.itemAtIndex(0) })
        const row = grid.contentItem.itemAtIndex(0)
        const loader = Array.prototype.filter.call(row.children, function(child) {
            return child.fieldName === "enabled"
        })[0]
        verify(!!loader && !!loader.item)
        compare(loader.item.width, loader.item.implicitWidth)
        grid.width = 300
        compare(loader.item.width, loader.item.implicitWidth)
    }

    function test_crop() {
        const item = createTemporaryObject(crop, testCase)
        tryVerify(function() { return item.ready })
        verify(item.setCrop(Qt.rect(0.1, 0.2, 0.4, 0.5)))
        verify(!item.setCrop(Qt.rect(0, 0, -0.1, 0.2)))
        verify(item.sourceRect.width > 0)
        const original = item.sourceRect
        item.rotate(90)
        compare(item.rotationAngle, 90)
        compare(item.sourceRect, original)
        item.aspectRatio = 1
        tryVerify(function() {
            return Math.abs(item.sourceRect.width - item.sourceRect.height) <= 1
        })
        item.reset()
        compare(item.rotationAngle, 0)
    }

    function test_range() {
        const range = createTemporaryObject(bounds, testCase)
        verify(range.commit(null, 0))
        compare(range.startValue, null)
        compare(range.endValue, 0)
        verify(!range.commit(" 1.1x", 1.2))
        verify(!range.commit(5, 4))
        verify(!range.valid)
        verify(!range.commit(-9, 0))
        verify(range.commit(-0.75, 4.25))
        verify(range.valid)
        compare(range.startValue, -0.75)
        compare(range.endValue, 4.25)
        verify(range.clear())
        compare(range.endValue, null)
        range.allowEmpty = false
        verify(!range.commit("", null))
        verify(!range.commit(Infinity, 0))
    }

    function test_buttons() {
        const box = createTemporaryObject(group, testCase)
        const children = box.contentChildren
        compare(children.length, 3)
        tryVerify(function() { return children[1].x > 0 })
        compare(children[1].size, EStyle.Small)
        box.enabled = false
        verify(!children[0].enabled)
        box.enabled = true
        verify(children[0].enabled)
        verify(!children[2].enabled)
        box.exclusive = true
        children[0].checked = true
        children[1].checked = true
        verify(!children[0].checked)
        box.orientation = Qt.Vertical
        tryVerify(function() { return children[1].y > 0 })
    }

    function test_grid() {
        const grid = createTemporaryObject(properties, testCase)
        verify(grid.setValue("count", "5"))
        compare(grid.object.count, 5)
        verify(!grid.setValue("count", "nan"))
        verify(!grid.setValue("mode", "c"))
        verify(grid.setValue("enabled", false))
        verify(grid.modified("enabled"))
        verify(grid.resetField("enabled"))
        compare(grid.object.enabled, true)
        verify(!grid.modified("enabled"))
        verify(!grid.setValue("unknown", 1))
        grid.object = {count: 6, mode: "b", enabled: true}
        verify(!grid.modified("count"))
        compare(grid.valueFor("count"), 6)
    }

    function test_tree() {
        const json = createTemporaryObject(viewer, testCase)
        json.sourceText = "{"
        verify(json.parseError.length > 0)
        compare(json.nodes.length, 0)
        json.sourceText = '{"a.b":{"value":[0,true,null]},"a":2}'
        compare(json.parseError, "")
        verify(json.nodes.length >= 6)
        verify(json.toggle('$["a.b"]'))
        verify(json.nodes.length < 5)
        json.filterText = "true"
        verify(json.nodes.some(function(n) { return n.path === '$["a.b"].value[1]' }))
        json.filterText = ""
        json.sourceText = "42"
        compare(json.nodes[0].value, 42)
        json.sourceText = ""
        const object = {}
        object.self = object
        json.value = object
        verify(json.parseError.length > 0)
    }

    function test_rows() {
        const list = createTemporaryObject(rows, testCase)
        compare(list.itemCount, 2)
        const original = list.itemAt(0)
        compare(original.text, "A")
        original.forceActiveFocus()
        original.validationMessage = "error"
        verify(!list.move(0.2, 1))
        verify(!list.remove(NaN))
        verify(list.move(0, 1))
        compare(list.itemAt(1), original)
        verify(original.activeFocus)
        verify(list.insert(0, {name: "Z"}))
        verify(!list.add())
        compare(list.itemAt(2).validationMessage, "error")
        verify(list.update(2, {name: "C"}))
        compare(list.itemAt(2).text, "C")
        verify(list.remove(1))
        compare(list.model[1].name, "C")
        verify(list.remove(0))
        verify(!list.remove(0))
        list.enabled = false
        verify(!list.add())
    }

    function test_query() {
        const filter = createTemporaryObject(query, testCase)
        verify(filter.addRule("available", "equals", true))
        verify(filter.addGroup("or"))
        verify(filter.addRule("price", "greater", 8, [1]))
        verify(filter.addRule("stock", "less", 3, [1]))
        verify(filter.matches({available: true, price: 5, stock: 2}))
        verify(!filter.matches({available: false, price: 12, stock: 1}))
        verify(!filter.matches({available: true, price: 1, stock: 10}))
        const tree = filter.toJSON()
        verify(filter.removeRule(0))
        verify(filter.restore(tree))
        compare(filter.rules.length, 2)
        verify(!filter.addRule("bad", "equals", 0))
        verify(!filter.restore('{"rules":[{"field":"stock","operator":"oops"}]}'))
        compare(filter.rules[1].rules.length, 2)
    }

    function test_filterEditors() {
        const filter = createTemporaryObject(query, testCase, {width: 480, height: 200})
        verify(filter.addGroup("or"))
        verify(filter.addRule("price", "greater", 8, [0]))
        const list = filter.contentItem
        tryVerify(function() { return !!list.itemAtIndex(2) })
        function editors(item) {
            if (item instanceof ESelect)
                return [item]
            let result = []
            for (let i = 0; i < item.children.length; ++i)
                result = result.concat(editors(item.children[i]))
            return result
        }
        const group = editors(list.itemAtIndex(1))
        const rule = editors(list.itemAtIndex(2))
        compare(group.length, 1)
        compare(rule.length, 2)
        compare(group[0].currentIndex, 1)
        compare(rule[0].currentText, "price")
        rule[0].activated(2)
        compare(filter.rules[0].rules[0].field, "stock")
    }

    width: 720
    height: 480
    visible: true
    when: windowShown
    name: "ExtendedControls"

    Component {
        id: group

        EButtonGroup {
            size: EStyle.Small

            EButton {
                text: "A"
                checkable: true
            }
            EButton {
                text: "B"
                checkable: true
            }
            EButton {
                text: "C"
                enabled: false
            }
        }
    }
    Component {
        id: rows

        EFormList {
            max: 3
            min: 1
            model: [{name: "A"}, {name: "B"}]
            itemDelegate: EInput {
                text: itemData.name
            }
        }
    }
    Component {
        id: bounds

        ERangeInput {
            maximum: 9
            minimum: -2
            precision: 2
        }
    }
    Component {
        id: marks

        EHighlight {
            keywords: ["a", "ab", ".+"]
            text: "Ab aB ab .+ <img src=x>"
        }
    }
    Component {
        id: stream

        ELogViewer {
            historyLimit: 3
        }
    }
    Component {
        id: viewer

        EJsonViewer {}
    }
    Component {
        id: query

        EFilterBuilder {
            fields: ["available", "price", "stock"]
        }
    }
    Component {
        id: crop

        EImageCropper {
            source: "qrc:/qt/qml/EUI/font/icons/AWS_DARK.svg"
        }
    }
    Component {
        id: properties

        EPropertyGrid {
            object: ({enabled: true, count: 4, mode: "a"})
            fields: [{name: "enabled"}, {name: "count"}, {name: "mode", options: ["a", "b"]}]
        }
    }
}
