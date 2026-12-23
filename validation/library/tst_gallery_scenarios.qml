import EUI 1.0
import "GalleryTestUtils.js" as GalleryUtils
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function cleanup() {
        ELocale.language = "zh"
    }

    function test_colorFormats_data() {
        return [{tag: "EColorPicker"}, {tag: "EColorPickerPanel"}]
    }

    function test_integerCardHeights_data() {
        return [{tag: "EDock"}, {tag: "ETextArea"}, {tag: "ETypography"}]
    }

    function test_tour_data() {
        return [{tag: "theme", index: 5}, {tag: "custom", index: 6}, {tag: "scroll", index: 7}]
    }

    function test_businessValues_data() {
        return [{tag: "ECheckBox", index: 6}, {tag: "ECheckBoxButton", index: 5},
            {tag: "ERadio", index: 5}, {tag: "ERadioButton", index: 5}]
    }

    function test_steps() {
        const steps = sample("ESteps", 5).children[0]
        compare(steps.stepWidth, steps.width * 0.3)
        verify(steps.select(2))
        verify(!steps.select(1))
        compare(steps.active, 2)
        verify(steps.select(0))
    }

    function test_folderPickerExamples() {
        const custom = sample("EFolderPicker", 3)
        verify(!custom.clearable)
        compare(custom.dialogTitle, ELocale.texts.PickerProjectFolder)
        compare(sample("EFolderPicker", 4).size, EStyle.Small)
    }

    function test_boardTags() {
        const content = sample("ETaskBoard", 6).children
        const board = content[0]
        mouseClick(board, 45, 80)
        compare(content[1].text, board.tasks[0].title)
        verify(board.moveTask("a", "doing"))
        compare(board.tasksFor("doing").length, 2)
    }

    function test_boardGuards() {
        const board = sample("ETaskBoard", 5).children[0]
        verify(!board.moveTask("a", "doing"))
        verify(!board.moveTask("a", "done"))
        verify(board.moveTask("b", "todo"))
        verify(board.moveTask("a", "doing"))
        compare(board.tasksFor("doing")[0].key, "a")
    }

    function test_backtopDuration() {
        const view = sample("EBacktop", 5)
        const button = view.children[1].children[0]
        compare(button.duration, 600)
        compare(button.visibilityHeight, 100)
        compare(button.target.contentY, 260)
        mouseClick(button)
        tryCompare(button.target, "contentY", 0)
    }

    function test_configuredSelect() {
        const content = sample("EConfigProvider", 5).children[0].children
        const select = content[0]
        compare(select.value, "a")
        mouseClick(content[1])
        compare(select.value, "reset")
        verify(select.empty)
        verify(select.selectValue("b"))
        compare(select.value, "b")
    }

    function sample(name, index) {
        const page = pageFor(name)
        const scenario = findChild(page, "showcase" + name + index)
        verify(scenario !== null)
        verify(waitForRendering(scenario))
        page.contentY = scenario.mapToItem(page.contentItem, 0, 0).y - 12
        verify(waitForRendering(scenario))
        return scenario.sample
    }

    function test_anchor() {
        const anchor = sample("EAnchor", 5).children[1]
        compare(anchor.currentIndex, 0)
        verify(anchor.scrollTo("#section3"))
        compare(anchor.target.contentY, 360)
        compare(anchor.currentIndex, 2)
        verify(anchor.scrollTo(3))
        compare(anchor.target.contentY, 540)
        verify(anchor.scrollTo(0))
        compare(anchor.target.contentY, 0)
    }

    function test_lazyCascader() {
        const cascade = sample("ECascader", 5)
        cascade.open()
        tryCompare(cascade.popup, "visible", true)
        verify(cascade.selectLevel(0, 0))
        compare(cascade.options[0].children, undefined)
        tryVerify(function() { return cascade.options[0].children !== undefined })
        verify(cascade.selectLevel(1, 0))
        compare(cascade.value, ["cn", "hz"])
    }

    function test_lazyTreeSelect() {
        const tree = sample("ETreeSelect", 5)
        verify(tree.toggleExpanded("remote"))
        compare(tree.treeOptions.length, 1)
        tryVerify(function() { return tree.treeOptions.length === 2 })
        verify(tree.checkNode("loaded", true))
        verify(tree.isSelected("loaded"))
        verify(tree.checkNode("loaded", false))
        verify(!tree.isSelected("loaded"))
    }

    function test_indicatorStyles() {
        const box = sample("ECheckBox", 7)
        compare(box.optRadius, 0)
        compare(box.optSize, 20)
        compare(box.color.toString(), "#a855f7")
        mouseClick(box)
        verify(!box.checked)
        const radio = sample("ERadio", 6)
        compare(radio.color.toString(), "#a855f7")
        compare(radio.optSize, 20)
        radio.checked = false
        mouseClick(radio)
        verify(radio.checked)
    }

    function test_editHistory() {
        const content = sample("ETextEditor", 7).children
        const rich = content[0]
        verify(!rich.showToolbar)
        const original = rich.plainText
        rich.editor.insert(rich.editor.length, "!")
        compare(rich.plainText, original + "!")
        mouseClick(content[1])
        compare(rich.plainText, original)
        mouseClick(content[2])
        compare(rich.plainText, original + "!")
    }

    function test_demoOrder() {
        const group = exampleCatalog.groups.find(function(entry) { return entry.index === "visual" })
        verify(!!group)
        const demos = group.children.filter(function(entry) { return entry.demo })
        verify(demos.some(function(entry) { return entry.index === "TokyoScene" }))
        verify(group.children.slice(-demos.length).every(function(entry) { return entry.demo }))
    }

    function test_adaptiveTextArea() {
        const input = createTemporaryObject(textArea, testCase, {width: 220, rows: 3})
        verify(input !== null)
        for (const size of [EStyle.Small, EStyle.Medium, EStyle.Large]) {
            input.size = size
            compare(input.height, Math.round(input.automaticHeight))
            compare(input.implicitHeight, input.height)
        }
        input.adaptiveHeight = false
        input.height = 120
        input.rows = 5
        compare(input.height, 120)
    }

    function test_breadcrumbContent() {
        const crumbs = sample("EBreadcrumb", 5).children[0]
        compare(crumbs.count, 3)
        const tag = crumbs.contentItem.children[1].children[0].item
        verify(tag.visible)
        compare(tag.text, "Project")
        compare(tag.styleType, EStyle.Primary)
        let selected = -1
        crumbs.clicked.connect(function(index) { selected = index })
        mouseClick(crumbs.contentItem.children[0].children[1])
        compare(selected, 0)
    }

    function test_asyncTabs() {
        const tabs = sample("ETabs", 5).children[0]
        compare(tabs.paneAt(1), null)
        verify(!tabs.select(3))
        verify(tabs.selectName("activity"))
        compare(tabs.currentIndex, 0)
        tryCompare(tabs, "currentIndex", 1)
        compare(tabs.activePane.text, ELocale.texts.Activity + ELocale.texts.IndependentTabContent)
        verify(tabs.select(0))
        verify(tabs.select(2))
        tryCompare(tabs, "currentIndex", 2)
        verify(tabs.paneAt(1) !== null)
    }

    function pageFor(name) {
        const entry = exampleCatalog.find(name)
        const definition = Qt.createComponent("../../example/qml/component/" + entry.source)
        tryCompare(definition, "status", Component.Ready)
        const page = createTemporaryObject(definition, testCase, {
            width: width, height: height, selectedComponent: name
        })
        verify(page !== null, definition.errorString())
        GalleryUtils.loadExamples(testCase, page)
        definition.destroy()
        return page
    }

    function test_configuredTooltip() {
        const content = sample("EConfigProvider", 6).children[0].children
        const table = content[1]
        compare(content[0].underline, "always")
        compare(content[0].styleType, EStyle.Primary)
        verify(table.showOverflowTooltip)
        compare(table.tooltipOptions.showAfter, 150)
        compare(table.tooltipOptions.placement, "bottom")
        compare(table.tooltipFormatter({cellValue: "example"}), ELocale.texts.DemoValuePrefix + "example")
    }

    function test_appServices() {
        const app = sample("EConfigProvider", 7)
        const buttons = findChild(app, "serviceButtons").children
        compare(app.useApp().message, app.message)
        mouseClick(buttons[0])
        mouseClick(buttons[0])
        tryCompare(app.message, "count", 1)
        mouseClick(buttons[1])
        tryCompare(app.modal, "visible", true)
        compare(app.modal.text, ELocale.texts.DemoReuseServices)
        app.modal.close()
        tryCompare(app.modal, "visible", false)
        app.message.closeAll()
    }

    function test_spinBoxSizing() {
        const page = pageFor("ESpinBox")
        const integer = findChild(page, "webFormInteger")
        const decimal = findChild(page, "webFormDecimal")
        verify(integer !== null && decimal !== null)
        compare(integer.implicitWidth, 140)
        compare(decimal.implicitWidth, 117)
        integer.size = EStyle.Small
        compare(integer.implicitWidth, 124)
        integer.size = EStyle.Large
        compare(integer.implicitWidth, 156)
        integer.controls = false
        compare(integer.implicitWidth, 102)
    }

    function test_initialColorFormat() {
        const picker = createTemporaryObject(hexPicker, testCase)
        verify(picker !== null)
        const panel = picker.popup.contentItem
        compare(picker.value, "#ff000080")
        compare(panel.value, picker.value)
        fuzzyCompare(panel.alpha, 128 / 255, 0.001)
        picker.selected = "#00ff0040"
        compare(picker.value, picker.selected)
        compare(panel.value, picker.selected)
        picker.initialFormat = "hex"
        compare(picker.value, "#4000ff00")
        compare(panel.value, picker.value)
    }

    function test_richText() {
        const rich = sample("ETextEditor", 5).children[0]
        compare(rich.editor.selectedText, "Qt Widgets")
        verify(rich.text.includes("https://www.qt.io"))
        verify(rich.applyFormat("italic", false))
        verify(!rich.currentFormat.italic)
        const list = sample("ETextEditor", 6).children[0]
        verify(list.text.includes("<ol"))
        list.editor.selectAll()
        verify(list.applyFormat("align", Qt.AlignHCenter))
        verify(list.applyFormat("list", "bullet"))
        verify(list.text.includes("<ul"))
    }

    function test_colorFormats(data) {
        const content = sample(data.tag, 5).children
        const picker = content[0]
        const formats = content[1]
        picker.value = "#ff0000"
        verify(formats.selectValue("rgb"))
        compare(picker.value, "rgba(255, 0, 0, 1)")
        compare(content[2].text, picker.value)
        verify(formats.selectValue("hex8"))
        compare(picker.value, "#ff0000ff")
        verify(formats.selectValue("hex"))
        compare(picker.value, "#ff0000")
        picker.value = ""
        verify(formats.selectValue("rgb"))
        compare(picker.value, "")
    }

    function test_integerCardHeights(data) {
        const page = pageFor(data.tag)
        verify(waitForRendering(page))
        const pending = [findChild(page, "galleryPageColumn")]
        let count = 0
        while (pending.length > 0) {
            const item = pending.pop()
            if (!item.visible)
                continue
            if (item.objectName === "galleryExamplePanel" && item.border.width > 0) {
                compare(item.height, Math.round(item.height))
                ++count
            }
            for (let i = 0; i < item.children.length; ++i)
                pending.push(item.children[i])
        }
        compare(count, page.exampleCount)
    }

    function test_lazyTree() {
        const content = sample("ETree", 6).children
        const tree = content[0]
        verify(tree.setExpanded("root", true))
        verify(tree.isLoading("root"))
        tryVerify(function() { return tree.getNode("root-2") !== null })
        verify(tree.setChecked("root", true))
        compare(tree.getCheckedKeys(true).sort(), ["root-1", "root-2"])
        mouseClick(content[1])
        mouseClick(content[1])
        compare(tree.visibleNodes.length, 5)
        verify(tree.getNode("extra-1") !== null)
        verify(tree.getNode("extra-2") !== null)
    }

    function test_businessValues(data) {
        const content = sample(data.tag, data.index).children
        const choice = content[0]
        verify(choice.checked)
        if (choice.modelValue !== undefined) {
            compare(choice.modelValue, 42)
            choice.modelValue = 0
            verify(!choice.checked)
            mouseClick(choice)
            compare(choice.modelValue, 42)
            compare(content[1].text, "42")
        } else {
            compare(choice.value, "yes")
            mouseClick(choice)
            compare(choice.value, "no")
            compare(content[1].text, "no")
            mouseClick(choice)
            compare(content[1].text, "yes")
        }
    }

    function test_autocomplete() {
        const group = sample("EAutocomplete", 6)
        group.width = 482
        tryCompare(group, "height", 84)
        group.width = 600
        tryCompare(group, "height", 40)
        for (let index = 0; index < 3; ++index) {
            const input = group.positions.items[index].item
            compare(input.height, 24 + index * 8)
            input.text = "an"
            compare(input.suggestions.length, 1)
            verify(input.choose(0))
            compare(input.text, "Banana")
        }
        const inputs = sample("EAutocomplete", 7).children
        verify(inputs[0].readOnly)
        verify(!inputs[1].enabled)
    }

    function test_wizard() {
        const content = sample("EWizard", 5).children
        const wizard = content[0]
        const status = content[1]
        const next = findChild(wizard, "wizardNext")
        const cancel = findChild(wizard, "wizardPrevious").parent.children[0]
        mouseClick(cancel)
        compare(status.text, ELocale.texts.DemoCanceled)
        mouseClick(next)
        compare(wizard.currentIndex, 1)
        mouseClick(next)
        verify(wizard.complete)
        compare(status.text, ELocale.texts.Completed)
        mouseClick(content[2])
        compare(wizard.currentIndex, 0)
        verify(!wizard.complete)
        compare(status.text, "")
    }

    function test_mediaAutoPlay() {
        const page = pageFor("EMediaPlayer")
        const scenario = findChild(page, "showcaseEMediaPlayer0")
        verify(scenario !== null)
        page.contentY = scenario.mapToItem(page.contentItem, 0, 0).y - 12
        verify(waitForRendering(scenario))
        const content = findChild(scenario, "galleryPreviewContent").children[0].children
        const player = content[1]
        const autoPlay = findChild(scenario, "mediaAutoPlay")
        verify(autoPlay !== null)
        verify(!player.autoPlay)
        mouseClick(autoPlay)
        verify(player.autoPlay)
        mouseClick(autoPlay)
        verify(!player.autoPlay)
        verify(scenario.code.includes("autoPlay: autoPlayBox.checked"))
    }

    function test_pastedMediaAndUpload() {
        const imports = "import EUI 1.0\nimport QtQuick 2.15\n\n"
        const upload = createTemporaryQmlObject(imports + exampleData.samples.EUploadExample, testCase)
        const media = createTemporaryQmlObject(imports + exampleData.samples.MediaPlayer, testCase)
        compare(upload.children[1].action, "")
        upload.children[0].text = "  https://example.com/upload  "
        compare(upload.children[1].action, "https://example.com/upload")
        upload.children[0].clear()
        compare(upload.children[1].action, "")
        compare(media.children[1].source.toString(), "")
        compare(media.children[1].duration, 0)
        verify(media.children[0].clearable)
    }

    function test_colorConfirmation() {
        const picker = sample("EColorPicker", 5).children[0]
        picker.value = "#80ff0000"
        picker.commitOnConfirm = true
        picker.show()
        tryCompare(picker.popup, "opened", true)
        const panel = picker.popup.contentItem
        verify(panel.selectColor("#00ff00"))
        picker.colorFormat = "hex8"
        compare(picker.value, "#ff000080")
        compare(panel.value, "#00ff00ff")
        verify(picker.cancel())
        compare(panel.value, "#ff000080")
        compare(picker.value, panel.value)
        tryCompare(picker.popup, "visible", false)
        picker.show()
        tryCompare(picker.popup, "opened", true)
        verify(panel.selectColor("#0000ff"))
        verify(picker.confirm())
        compare(picker.value, "#0000ffff")
    }

    function test_examples(data) {
        ELocale.language = "en"
        const page = pageFor(data.tag)
        tryCompare(page, "exampleCount", data.total)
        for (let index = data.first; index < data.total; ++index) {
            const name = "showcase" + data.tag + index
            const scenario = findChild(page, name)
            verify(scenario !== null, name)
            verify(scenario.title.length > 0)
            verify(scenario.sample !== null)
            verify(scenario.sample.height > 0)
            const source = findChild(scenario, "galleryCodeExpander")
            compare(source.displayedCode, scenario.code)
            verify(source.displayedCode.startsWith("import EUI 1.0"))
            const copy = createTemporaryQmlObject(source.displayedCode, sourceHost, name)
            verify(copy !== null)
        }
    }

    function test_tour(data) {
        const preview = sample("ETour", data.index)
        const tour = findChild(preview, "tour")
        verify(tour !== null)
        mouseClick(preview.children[1])
        tryCompare(tour, "opened", true)
        const next = findChild(tour.contentItem, "tourNext")
        verify(next !== null)
        verify(waitForRendering(next))
        if (data.index === 7) {
            const target = tour.target
            compare(target.text, ELocale.texts.DemoDistantAction)
            const view = preview.children[2].contentItem
            tryVerify(function() { return view.contentY > 700 })
        } else {
            compare(tour.target, preview.children[0])
            if (data.index === 5) {
                compare(next.text, ELocale.texts.DemoContinue)
                verify(!tour.showClose)
            } else {
                verify(!!tour.headerDelegate && !!tour.descriptionDelegate && !!tour.indicatorsDelegate)
            }
            mouseClick(next)
            tryCompare(tour, "currentStep", 1)
            compare(tour.target, null)
        }
        mouseClick(next)
        tryCompare(tour, "visible", false)
    }

    function test_examples_data() {
        return [
            {tag: "EAnchor", first: 5, total: 6},
            {tag: "EAutocomplete", first: 6, total: 8},
            {tag: "EBacktop", first: 5, total: 7},
            {tag: "EBreadcrumb", first: 5, total: 6},
            {tag: "ECascader", first: 5, total: 6},
            {tag: "ECheckBox", first: 6, total: 8},
            {tag: "ECheckBoxButton", first: 5, total: 6},
            {tag: "EColorPicker", first: 5, total: 7},
            {tag: "EColorPickerPanel", first: 5, total: 6},
            {tag: "EConfigProvider", first: 5, total: 8},
            {tag: "EForm", first: 6, total: 7},
            {tag: "ERadio", first: 5, total: 7},
            {tag: "ERadioButton", first: 5, total: 6},
            {tag: "ESteps", first: 5, total: 6},
            {tag: "ETabs", first: 5, total: 6},
            {tag: "ETaskBoard", first: 5, total: 7},
            {tag: "ETextEditor", first: 5, total: 8},
            {tag: "ETour", first: 5, total: 8},
            {tag: "ETree", first: 6, total: 7},
            {tag: "ETreeSelect", first: 5, total: 6},
            {tag: "EWizard", first: 5, total: 6}
        ]
    }

    function test_backtop() {
        const view = sample("EBacktop", 6)
        const button = view.children[1].children[0]
        const original = button.target
        const switcher = view.children[3]
        const label = view.children[1].children[1]
        compare(original.contentY, 260)
        original.contentY = 156
        compare(switcher.text, ELocale.texts.DemoSwitchBacktop)
        compare(label.text, ELocale.texts.DemoBacktopTarget.arg("A"))
        mouseClick(switcher)
        const alternate = button.target
        verify(alternate !== original)
        compare(alternate.contentY, 260)
        compare(label.text, ELocale.texts.DemoBacktopTarget.arg("B"))
        mouseClick(button)
        tryCompare(alternate, "contentY", 0)
        compare(original.contentY, 156)
        mouseClick(switcher)
        compare(button.target, original)
        compare(original.contentY, 156)
        compare(label.text, ELocale.texts.DemoBacktopTarget.arg("A"))
        mouseClick(button)
        tryCompare(original, "contentY", 0)
        mouseClick(switcher)
        compare(button.target, alternate)
        compare(alternate.contentY, 0)
    }

    function test_asyncForm() {
        const content = sample("EForm", 6).children
        const form = content[0]
        const actions = content[1].children
        const status = content[2]
        const name = form.getField("profile.name")
        const email = form.getField("profile.email")
        name.field.text = "Ab"
        email.field.text = "invalid"
        mouseClick(actions[0])
        tryCompare(name, "hasValidationError", true)
        tryCompare(email, "hasValidationError", true)
        mouseClick(actions[1])
        compare(name.hasValidationError, false)
        compare(email.hasValidationError, false)
        name.field.text = "Ada"
        email.field.text = "Used@EXAMPLE.com"
        wait(0)
        mouseClick(actions[0])
        verify(form.validating)
        compare(status.text, ELocale.texts.Validating)
        tryCompare(email, "validationMessage", ELocale.texts.DemoEmailTaken)
        compare(status.text, ELocale.texts.DemoCheckForm)
        email.field.text = "ada@example.com"
        wait(0)
        mouseClick(actions[0])
        tryCompare(status, "text", ELocale.texts.DemoFieldsPassed)
        mouseClick(actions[2])
        compare(name.field.text, "")
        compare(email.field.text, "ada@example.com")
    }

    function test_mediaErrorAction() {
        const page = pageFor("EMediaPlayer")
        const scenario = findChild(page, "showcaseEMediaPlayer3")
        verify(scenario !== null)
        verify(scenario.code.includes("example.mp4"))
        page.contentY = scenario.mapToItem(page.contentItem, 0, 0).y - 12
        verify(waitForRendering(scenario))
        const content = findChild(scenario, "galleryPreviewContent").children[0].children
        const missing = findChild(content[0], "loadMissingMedia")
        verify(missing !== null)
        const player = content[1]
        const failures = []
        player.failed.connect(function(message) { failures.push(message) })
        mouseClick(missing)
        compare(content[0].text, "file:///eui-missing-media/example.mp4")
        compare(player.source.toString(), content[0].text)
        tryVerify(function() { return failures.length > 0 })
        verify(failures[0].length > 0)
        compare(content[2].text, failures[0])
        verify(content[0].clearable)
        const clear = Array.prototype.find.call(content[0].children, function(child) { return child.canClear })
        verify(!!clear)
        mouseClick(clear)
        tryCompare(player, "errorString", "")
        compare(player.source.toString(), "")
        compare(content[2].text, ELocale.texts.WaitingForAMediaURL)
    }

    height: 760
    width: 1048
    visible: true
    when: windowShown
    name: "GalleryScenarios"

    Component {
        id: hexPicker

        EColorPicker {
            property string initialFormat: "hex8"
            property string selected: "#ff000080"

            showAlpha: true
            value: selected
            colorFormat: initialFormat
        }
    }
    Component {
        id: textArea

        ETextArea { }
    }
    Item {
        id: sourceHost

        width: 640
        visible: false
    }
}
