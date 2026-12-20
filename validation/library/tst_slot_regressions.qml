import EUI 1.0
import "../../example/qml/component/PrimeSamples.js" as Samples
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function cleanup() {
        ETheme.setDark(false)
        ELocale.language = "zh"
    }

    function test_schedulerLanguage_data() {
        return ["month", "week", "day"].map(function(view) { return {tag: view, view: view} })
    }

    function test_inplaceClick_data() {
        return ["default", "passive", "tag", "button", "sample"].map(function(name) { return {tag: name, display: name} })
    }

    function luminance(color) {
        function linear(value) {
            return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
    }

    function test_intrinsicSlots_data() {
        const rows = []
        for (const name of ["ESelect", "ECheckBoxGroup", "EInputTag", "ESpinBox"]) {
            for (const dark of [false, true]) {
                for (const itemWidth of [180, 400])
                    rows.push({tag: name + "-" + dark + "-" + itemWidth,
                        typeName: name, dark: dark, itemWidth: itemWidth})
            }
        }
        return rows
    }

    function test_listClickForwarding() {
        const item = createTemporaryQmlObject("import EUI 1.0\nEList { width: 320; height: 200; "
            + "property var clickedRow: null; property int clickedIndex: -1; "
            + "items: ['Alpha', 'Beta']; onItemClicked: function(row, index) { clickedRow = row; clickedIndex = index } }", testCase)
        verify(item !== null)
        tryVerify(function() { return item.view !== null })
        item.view.itemClicked("Beta", 1)
        compare(item.clickedRow, "Beta")
        compare(item.clickedIndex, 1)
    }

    function test_schedulerKeepsActiveView() {
        const item = createTemporaryQmlObject("import EUI 1.0\nEScheduler {width: 600; height: 360}", testCase)
        const week = findChild(item, "schedulerView-week")
        const month = findChild(item, "schedulerView-month")
        verify(week !== null && month !== null)
        verify(month.checked)
        mouseClick(week)
        compare(item.view, "week")
        verify(week.checked)
        mouseClick(week)
        verify(week.checked)
        verify(!month.checked)
        item.view = "month"
        verify(month.checked && !week.checked)
    }

    function test_loadingBlocksWheel() {
        const view = createTemporaryQmlObject("import QtQuick 2.15\nFlickable { width: 240; height: 160; contentHeight: 1000 }", testCase)
        const loading = createTemporaryQmlObject("import EUI 1.0\nELoading {}", view)
        verify(loading !== null)
        loading.target = view
        verify(waitForItemPolished(view))
        mouseWheel(view, 200, 140, 0, -120)
        wait(30)
        compare(view.contentY, 0)
        loading.lock = false
        mouseWheel(view, 200, 140, 0, -120)
        tryVerify(function() { return view.contentY > 0 })
    }

    function test_iftaLabelExternalTargetRestores() {
        const input = createTemporaryQmlObject("import EUI 1.0\nEInput { height: 36; topPadding: 6 }", testCase)
        const label = createTemporaryQmlObject("import EUI 1.0\nEIftaLabel { height: 60 }", testCase)
        label.target = input
        compare(input.height, 60)
        compare(input.topPadding, 18)
        label.fixed = false
        compare(input.height, 36)
        compare(input.topPadding, 6)
        label.fixed = true
        compare(input.height, 60)
        label.destroy()
        wait(0)
        compare(input.height, 36)
        compare(input.topPadding, 6)
        input.destroy()
        wait(0)
    }

    function test_schedulerLanguage(data) {
        const item = createTemporaryQmlObject("import EUI 1.0\nEScheduler {width: 840; height: 580}", testCase)
        item.date = new Date(2026, 9, 12)
        item.view = data.view
        for (const language of ["en", "zh", "en"]) {
            ELocale.language = language
            verify(waitForItemPolished(item))
            const weekday = findChild(item, "schedulerWeekday")
            const dateLabel = findChild(item, "schedulerDayLabel")
            verify(weekday !== null && dateLabel !== null)
            compare(weekday.text, language === "zh" ? "周一" : "Mon")
            if (data.view !== "month")
                verify(dateLabel.text.indexOf(language === "zh" ? "周一" : "Mon") === 0)
        }
        item.destroy()
        wait(0)
    }

    function test_tagOptionalAvatar() {
        const item = createTemporaryQmlObject("import EUI 1.0\nETag { text: 'EUI' }", testCase)
        const loader = findChild(item, "tagAvatarLoader")
        verify(loader !== null)
        compare(loader.active, false)
        compare(loader.item, null)
        item.iconSource = EIcons.CHECK
        compare(loader.item, null)
        item.avatarSource = "data:image/svg+xml;base64,PHN2ZyB4bWxucz0naHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmcnIHdpZHRoPScxNicgaGVpZ2h0PScxNic+PHJlY3Qgd2lkdGg9JzE2JyBoZWlnaHQ9JzE2JyBmaWxsPSdibHVlJy8+PC9zdmc+"
        tryVerify(function() { return loader.item !== null })
        tryCompare(loader.item, "loaded", true)
        compare(loader.item.width, item.implicitHeight - 4)
        item.avatarSource = ""
        compare(loader.item, null)
        item.destroy()
        wait(0)
    }

    function test_sampleContrast(data) {
        ETheme.setDark(data.dark)
        ELocale.language = data.language
        const label = data.labelKey ? ELocale.texts[data.labelKey] : data.text
        verify(label.length > 0)
        const item = createTemporaryQmlObject(data.code, testCase)
        verify(item !== null)
        verify(waitForItemPolished(item))
        const pending = [item]
        let checked = 0
        while (pending.length) {
            const child = pending.pop()
            if (child.text === label) {
                compare(child.parent.color.a, 1)
                const text = luminance(child.color)
                const surface = luminance(child.parent.color)
                verify((Math.max(text, surface) + 0.05) / (Math.min(text, surface) + 0.05) >= 4.5)
                ++checked
            }
            const children = child.children || []
            for (let index = 0; index < children.length; ++index)
                pending.push(children[index])
        }
        compare(checked, 1)
        item.destroy()
        wait(0)
    }

    function test_sampleContrast_data() {
        const rows = []
        const scenes = [
            {name: "EDeferred", cases: 5, prefix: "PrimeDeferredCase", labelKey: "DemoScrollDown"},
            {name: "EAnimateOnScroll", cases: 5, prefix: "PrimeAnimateOnScrollCase", labelKey: "DemoScrollDown"},
            {name: "ERipple", cases: 5, prefix: "PrimeRippleCase", labelKey: "DemoClickAnywhere"},
            {name: "EDropdown", cases: 1, prefix: "PrimeDropdownCase", text: "Right-click anywhere"}
        ]
        for (const scene of scenes) {
            for (let index = 1; index <= scene.cases; ++index) {
                const title = scene.prefix + index
                const matches = Samples.definitions[scene.name].cases.filter(function(entry) {
                    return entry.title === title
                })
                compare(matches.length, 1, title)
                for (const dark of [false, true]) {
                    for (const language of ["zh", "en"])
                        rows.push({tag: title + "-" + dark + "-" + language, code: matches[0].code,
                            dark: dark, language: language, labelKey: scene.labelKey || "", text: scene.text || ""})
                }
            }
        }
        compare(rows.length, 64)
        return rows
    }

    function test_treeRowSignalPayloads() {
        const source = "import EUI 1.0\nETable { width: 400; height: 240; rowKey: 'id' }"
        const item = createTemporaryQmlObject(source, testCase)
        item.editable = true
        item.columns = [{prop: "name", label: "Name", editable: true}]
        let root = {id: 9, name: "Leaf"}
        for (let level = 8; level > 0; --level)
            root = {id: level, name: "Branch", children: [root]}
        item.model = [root]
        let clicked = 0
        let expanded = 0
        let closed = 0
        item.rowClicked.connect(function(row, index) {
            verify(row === root)
            compare(index, 0)
            ++clicked
        })
        item.expandChange.connect(function(row, opened) {
            verify(row === root)
            compare(opened, true)
            ++expanded
        })
        item.editClosed.connect(function(row, column, committed) {
            verify(row === root)
            verify(column === item.columnModel[0])
            compare(committed, false)
            ++closed
        })
        let releasedRoot = false
        item.currentChange.connect(function(current, previous) {
            if (previous === root)
                releasedRoot = true
        })
        verify(item.selectRow(0))
        verify(item.toggleRowExpansion(root, true))
        verify(item.editCell(root, "name"))
        verify(item.cancelEdit())
        compare(closed, 1)
        compare(clicked, 1)
        compare(expanded, 1)
        item.model = [{id: 10, name: "Flat"}]
        verify(releasedRoot)
    }

    function test_intrinsicSlots(data) {
        ETheme.setDark(data.dark)
        const fixtures = {
            ESelect: "multiple: true; value: [1]; model: [{label: 'One', value: 1}]; tagDelegate: Component { EText { text: parent.label } }",
            ECheckBoxGroup: "options: [{label: 'One', value: 1}]; optionDelegate: Component { EText { text: parent.label } }",
            EInputTag: "value: ['Alpha']; tagDelegate: Component { EText { text: parent.tag } }",
            ESpinBox: "prefixComponent: Component { EText { text: 'Prefix' } } suffixComponent: Component { EText { text: 'Suffix' } }"
        }
        const item = createTemporaryQmlObject("import EUI 1.0\nimport QtQuick 2.15\n"
            + data.typeName + " { width: " + data.itemWidth + "; " + fixtures[data.typeName] + " }", testCase)
        verify(item !== null)
        verify(waitForItemPolished(item))
        wait(20)
        verify(item.implicitHeight > 0)
        if (data.typeName === "ESpinBox") {
            for (const name of ["spinBoxPrefix", "spinBoxSuffix"]) {
                const loader = findChild(item, name)
                verify(loader !== null && loader.item !== null)
                verify(loader.width > 0 && loader.height > 0)
                compare(loader.height, loader.item.implicitHeight)
            }
        } else {
            verify(item.contentItem.children.length > 0)
        }
        item.width = 120
        verify(waitForItemPolished(item))
        item.enabled = false
        wait(0)
        item.destroy()
        wait(0)
    }

    function test_inplaceClick(data) {
        const displays = {
            default: "",
            passive: "displayComponent: Rectangle { implicitWidth: 160; implicitHeight: 32 }",
            tag: "displayComponent: ETag { text: 'Edit account' }",
            button: "displayComponent: EButton { text: 'Edit account' }"
        }
        const code = data.display === "sample" ? Samples.definitions.EInplace.cases[3].code
            : "import EUI 1.0\nimport QtQuick 2.15\nEInplace { width: 320; text: 'Edit'; "
                + displays[data.display] + " EInput { text: 'Value' } }"
        const item = createTemporaryQmlObject(code, testCase)
        verify(item !== null)
        verify(waitForItemPolished(item))
        item.enabled = false
        mouseClick(item, 60, 16)
        compare(item.active, false)
        item.enabled = true
        let opened = 0
        item.opened.connect(function() { ++opened })
        mouseClick(item, 60, 16)
        tryCompare(item, "active", true)
        compare(opened, 1)
        tryVerify(function() { return item.item !== null && item.item.activeFocus })
        item.item.selectAll()
        keyClick(Qt.Key_X)
        compare(item.item.text, "x")
        mouseClick(item, item.width - 16, 16)
        tryCompare(item, "active", false)
        mouseClick(item, 60, 16)
        tryCompare(item, "active", true)
        tryVerify(function() { return item.item !== null && item.item.activeFocus })
        keyClick(Qt.Key_Escape)
        tryCompare(item, "active", false)
        compare(opened, 2)
    }

    width: 800
    height: 600
    visible: true
    when: windowShown
    name: "SlotRegressions"
}
