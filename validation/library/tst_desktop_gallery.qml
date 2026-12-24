import EUI 1.0
import "GalleryTestUtils.js" as GalleryUtils
import "../../example/qml/component" as Gallery
import "../../example/qml/component/PrimeSamples.js" as Samples
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function cleanup() {
        ETheme.setDark(false)
        ELocale.language = "zh"
    }

    function test_catalogDocumentation_data() {
        return [{tag: "zh"}, {tag: "en"}]
    }

    function test_dateConstraints_data() {
        return [{tag: "EDatePicker"}, {tag: "EDatePickerPanel"}]
    }

    function test_localizedNavigationBadge_data() {
        return [{tag: "zh", language: "zh"}, {tag: "en", language: "en"}]
    }

    function test_basicPreviewAlignment_data() {
        return [{tag: "EText", item: "galleryTextBody"}, {tag: "EIcon", item: "galleryIconSearch"}]
    }

    function test_newComponents_data() {
        const entries = []
        exampleCatalog.groups.forEach(function(group) {
            group.children.forEach(function(entry) {
                if (entry.introducedIn === "1.3.0")
                    entries.push({tag: entry.index, name: entry.index})
            })
        })
        compare(entries.length, 26)
        return entries
    }

    function test_pendingColumnLayout() {
        const page = createTemporaryObject(pendingPage, null)
        verify(page !== null)
        page.spacer.height = 900
        tryCompare(page, "layoutReady", true)
        tryCompare(page.section, "y", 900)
        compare(page.section.loadedCard, null)
        page.contentY = 900
        tryVerify(function() { return page.section.loadedCard !== null })
    }

    function test_desktopTechnology() {
        const app = createTemporaryObject(appComponent, null)
        verify(app !== null)
        const version = findChild(app, "galleryVersion")
        verify(version !== null)
        const technology = version.parent.children[0]
        compare(technology.text, "Qt \u00b7 Desktop")
        compare(technology.Accessible.description, "Qt Quick \u00b7 QML")
        app.close()
    }

    function test_iconGridColumns() {
        const page = createTemporaryObject(basicPage, testCase, {width: 588, height: 760, selectedComponent: "EIcon"})
        tryVerify(function() { return findChild(page, "galleryIconGrid") !== null })
        const grid = findChild(page, "galleryIconGrid")
        tryCompare(grid, "columnCount", 3)
        compare(grid.cellWidth, Math.floor(grid.width / 3))
    }

    function test_overviewFeaturedPosition() {
        const overview = createTemporaryObject(overviewComponent, testCase, {width: 960, height: 720})
        const header = findChild(overview, "galleryOverviewSummary").parent
        const hero = findChild(overview, "galleryOverviewHero")
        verify(waitForItemPolished(overview))
        compare(hero.y, header.y + header.height + hero.parent.spacing)
    }

    function test_unloadPageBeforeLayout() {
        if (typeof failOnWarning === "function")
            failOnWarning(/.*(invalid context|updateExampleCount|TypeError:|ReferenceError:).*/)
        const loader = createTemporaryObject(tableLoader, testCase)
        compare(loader.status, Loader.Ready)
        loader.active = false
        wait(0)
        compare(loader.item, null)
        loader.active = true
        tryCompare(loader.item, "layoutReady", true)
    }

    function test_toolbarPadding() {
        const bar = createTemporaryObject(toolbarComponent, testCase)
        compare(bar.contentItem.x, 8)
        compare(bar.contentItem.y, 8)
        compare(bar.implicitHeight, EDefaultConfig.controlHeight(bar.size) + 16)
        bar.horizontalPadding = 12
        bar.verticalPadding = 4
        compare(bar.availableWidth, bar.width - 24)
        compare(bar.implicitHeight, EDefaultConfig.controlHeight(bar.size) + 8)
    }

    function test_componentVersions() {
        for (const group of exampleCatalog.groups) {
            for (const entry of group.children)
                compare(entry.isNew, entry.introducedIn === exampleUpdater.currentVersion, entry.index)
        }
        for (const name of ["EFilePicker", "EFolderPicker", "EToolBar", "ECodeView", "ECommandPalette", "EWizard"]) {
            compare(exampleCatalog.find(name).introducedIn, "1.2.0")
            compare(exampleCatalog.find(name).isNew, exampleUpdater.currentVersion === "1.2.0")
        }
    }

    function test_scrollAnimationLocale() {
        const sample = Samples.definitions.EAnimateOnScroll.cases[0]
        const view = createTemporaryQmlObject(sample.code, sourceHost, sample.name)
        const hint = view.contentItem.children[0].children[0]
        const label = view.contentItem.children[1].target.children[0].children[0]
        for (const language of ["zh", "en"]) {
            ELocale.language = language
            compare(hint.text, ELocale.texts.DemoScrollDown)
            compare(label.text, language === "zh" ? "滚动动画" : "Scroll animation")
        }
    }

    function test_overviewPreviewOnLanguageChange() {
        const overview = createTemporaryObject(overviewComponent, testCase, {width: 960, height: 720})
        const table = findChild(overview, "galleryTablePreview")
        verify(table !== null)
        for (const language of ["en", "zh", "en"]) {
            ELocale.language = language
            verify(findChild(overview, "galleryTablePreview") === table)
            compare(table.columns[0].label, ELocale.texts.Project)
            compare(findChild(overview, "galleryFeaturedTable").text, ELocale.texts.Table)
        }
    }

    function test_overviewComponentCount() {
        ELocale.language = "zh"
        const overview = createTemporaryObject(overviewComponent, testCase, {width: 960, height: 720})
        const summary = findChild(overview, "galleryOverviewSummary")
        verify(summary !== null)
        compare(overview.libraryComponentCount, overview.componentCount - 1)
        compare(summary.text, overview.libraryComponentCount + " 个组件 · 交互示例")
        ELocale.language = "en"
        compare(summary.text, overview.libraryComponentCount + " components · Interactive examples")
    }

    function test_basicPreviewAlignment(data) {
        const page = createTemporaryObject(basicPage, testCase, {width: 960, height: 760, selectedComponent: data.tag})
        tryVerify(function() { return findChild(page, data.item) !== null })
        if (data.tag === "EIcon")
            compare(findChild(page, "galleryIconCopyCode").text, ELocale.texts.CopySource)
        const item = findChild(page, data.item)
        tryVerify(function() { return item.mapToItem(page, 0, 0).y > 0 })
        verify(waitForItemPolished(page))
        const top = item.mapToItem(page, 0, 0).y
        compare(top, Math.round(top))
    }

    function test_previewAlignment() {
        for (const sample of [exampleCard, exampleCase]) {
            const card = createTemporaryObject(sample, testCase, {title: "Title", description: "Line", width: 480})
            const preview = findChild(card, "galleryPreview")
            verify(preview !== null)
            const top = function() { return preview.mapToItem(card, 0, 0).y }
            tryVerify(function() { return top() > 0 })
            const single = top()
            compare(single, Math.round(single))
            card.description = "First\nSecond"
            tryVerify(function() { return top() > single })
            compare(top(), Math.round(top()))
            card.description = "Line"
            tryVerify(function() { return top() === single })
        }
    }

    function test_virtualTreeOnLanguageChange() {
        const loader = createTemporaryObject(treeLoader, testCase)
        const tree = loader.item
        const rows = findChild(tree, "treeRows")
        verify(rows !== null)
        for (const language of ["en", "zh", "en"]) {
            ELocale.language = language
            tryCompare(rows, "count", 1000)
            rows.positionViewAtIndex(999, ListView.End)
            tryVerify(function() { return rows.itemAtIndex(999) !== null })
            const label = language === "en" ? "Node 1000" : "节点 1000"
            compare(rows.itemAtIndex(999).entry.label, label)
            verify(tree.select("999"))
            compare(tree.currentNode.label, label)
            rows.positionViewAtBeginning()
        }
        loader.active = false
        wait(0)
        compare(loader.item, null)
    }

    function test_groupedTablePreview() {
        const loader = createTemporaryObject(tableLoader, testCase)
        const page = loader.item
        tryVerify(function() { return findChild(page, "advancedEditingTable") !== null })
        verify(waitForItemPolished(page))
        compare(findChild(page, "showcaseETableAvatars"), null)
        compare(findChild(page, "advancedSpreadsheetTable"), null)
        const table = findChild(page, "advancedEditingTable")
        for (const language of ["en", "zh", "en"]) {
            ELocale.language = language
            compare(table.model[0].department, ELocale.texts.DemoDevelopment)
            compare(table.model[1].department, ELocale.texts.Design)
        }
        GalleryUtils.loadExamples(testCase, page)
        verify(findChild(page, "showcaseETableAvatars") !== null)
        verify(findChild(page, "advancedSpreadsheetTable") !== null)
    }

    function test_overviewTooltipDuringNavigation() {
        if (typeof failOnWarning === "function")
            failOnWarning(/.*cannot find any window to open popup in.*/)
        const window = createTemporaryObject(appComponent, null)
        verify(window !== null)
        try {
            const loader = findChild(window, "galleryLoader")
            verify(waitForRendering(window.contentItem))
            tryCompare(loader, "status", Loader.Ready, 20000)
            const page = loader.item
            const card = findChild(page, "galleryFeaturedInput")
            verify(card !== null)
            page.contentY = Math.max(0, card.mapToItem(page.contentItem, 0, 0).y - 24)
            verify(waitForItemPolished(page))
            card.hoverEnabled = true
            mouseMove(card, 8, 10)
            tryCompare(card, "hovered", true)
            window.showComponent(exampleCatalog.find("EFolderPicker"))
            tryCompare(loader, "status", Loader.Ready, 20000)
            compare(loader.item.selectedComponent, "EFolderPicker")
            wait(550)
        } finally {
            window.close()
        }
    }

    function test_dateConstraints(data) {
        const definition = Qt.createComponent("../../example/qml/component/SelectionExamples.qml")
        tryCompare(definition, "status", Component.Ready)
        const page = createTemporaryObject(definition, testCase,
            {width: 960, height: 760, selectedComponent: data.tag})
        GalleryUtils.loadExamples(testCase, page)
        const sample = findChild(page, "showcase" + data.tag + "1")
        verify(sample !== null)
        const picker = findChild(sample, "galleryPreviewContent").children[0]
        const allowed = function(value) {
            if (data.tag === "EDatePicker")
                return picker.commitDate(value)
            return picker.dateAllowed(picker.parseDate(value))
        }
        verify(!allowed("2025-12-31"))
        verify(allowed("2026-01-01"))
        verify(!allowed("2026-01-03"))
        verify(!allowed("2026-01-04"))
        verify(allowed("2026-12-31"))
        verify(!allowed("2027-01-01"))
        verify(sample.code.indexOf(picker.minDate) >= 0)
        verify(sample.code.indexOf(picker.maxDate) >= 0)
    }

    function test_sliderDocumentationResize() {
        const api = createTemporaryObject(sliderDocumentation, testCase)
        for (const width of [997, 540, 997]) {
            api.width = width
            ELocale.language = width === 540 ? "en" : "zh"
            verify(waitForItemPolished(api))
            const viewport = findChild(api, "galleryApiTableViewport")
            compare(viewport.contentWidth, viewport.width)
            const row = findChild(api, "galleryApiRow")
            compare(row.entry.name, "value")
            const details = findChild(row, "galleryApiDetails")
            const description = findChild(row, "galleryApiDescription")
            const value = findChild(row, "galleryApiDefaultValue")
            compare(value.text, "0")
            verify(details.text.indexOf("from") >= 0 && details.text.indexOf("to") >= 0)
            verify(details.y >= description.y + description.implicitHeight)
            verify(row.height >= details.y + details.implicitHeight)
            if (width === 540)
                verify(description.y >= value.parent.y + value.implicitHeight)
            else
                verify(description.x + description.width <= value.parent.x)
        }
    }

    function test_localizedNavigationBadge(data) {
        ELocale.language = data.language
        const app = createTemporaryObject(appComponent, null)
        verify(app !== null)
        app.showComponent(exampleCatalog.find("ECompare"))
        verify(waitForItemPolished(app.contentItem))
        const pending = [app.contentItem]
        let badge = null
        while (pending.length > 0) {
            const item = pending.pop()
            if (item.objectName === "galleryNavEntry" && item.entry.index === "ECompare")
                badge = findChild(item, "galleryNavNewBadge")
            const children = item.children || []
            for (let index = 0; index < children.length; ++index)
                pending.push(children[index])
        }
        verify(badge !== null)
        compare(badge.visible, exampleUpdater.currentVersion === "1.3.0")
        compare(badge.item !== null, badge.visible)
        compare(badge.text, data.language === "zh" ? "新增" : "New")
        const loader = findChild(app.contentItem, "galleryLoader")
        tryVerify(function() { return loader.item !== null && loader.item.selectedComponent === "ECompare" })
        let captured = false
        verify(loader.item.grabToImage(function(image) {
            captured = image !== null
        }))
        tryVerify(function() { return captured })
        app.close()
    }

    function test_newComponents(data) {
        const entry = exampleCatalog.find(data.name)
        compare(entry.introducedIn, "1.3.0")
        compare(entry.isNew, exampleUpdater.currentVersion === "1.3.0")
        compare(entry.demo, false)
        const definition = Qt.createComponent("../../example/qml/component/" + entry.source)
        tryCompare(definition, "status", Component.Ready)
        const page = createTemporaryObject(definition, testCase,
            {width: 960, height: 760, selectedComponent: data.name})
        verify(waitForItemPolished(page))
        GalleryUtils.loadExamples(testCase, page)
        const expectedCount = Samples.definitions[data.name].cases.length
        verify(expectedCount >= 5)
        tryCompare(page, "exampleCount", expectedCount)
        const badge = findChild(page, "galleryDetailNewBadge")
        verify(badge !== null)
        compare(badge.visible, exampleUpdater.currentVersion === "1.3.0")
        verify(badge.text.indexOf("1.3.0") >= 0)
        for (let index = 0; index < expectedCount; ++index) {
            const scenario = findChild(page, "showcase" + data.name + index)
            verify(scenario !== null)
            const object = createTemporaryQmlObject(scenario.code, sourceHost, scenario.objectName)
            verify(object !== null)
        }
        compare(exampleCatalog.find("EButton").isNew, false)
        compare(exampleCatalog.find("EAnimation").isNew, false)
        definition.destroy()
    }

    function test_catalogDocumentation(data) {
        ELocale.language = data.tag
        const matches = exampleCatalog.filtered("table").map(function(group) {
            compare(group.children.length, 1)
            return group.children[0].index
        }).sort()
        compare(matches, ["EPivotPanel", "ETable"])
        const names = []
        for (const group of exampleCatalog.groups) {
            for (const entry of group.children) {
                if (entry.demo)
                    continue
                names.push(entry.index)
                const properties = exampleCatalog.documentation(entry.index).properties
                verify(properties.length > 0, entry.index)
                for (const prop of properties)
                    verify(prop.description.length > 0, entry.index + "." + prop.name)
            }
        }
        compare(names.length, 204)
        const defaults = [
            ["EIcon", "gradientColors", "[]"],
            ["ECountdown", "duration", "600"],
            ["ETrigger", "persistent", "false"],
            ["ELoadingBar", "strokeWidth", "3"],
            ["EMultiColumnSelect", "suffixIcon", "EIcons.CHEVRON_DOWN"]
        ]
        for (const entry of defaults) {
            const field = exampleCatalog.documentation(entry[0]).properties.find(function(prop) {
                return prop.name === entry[1]
            })
            verify(!!field, entry[0] + "." + entry[1])
            compare(field.defaultValue, entry[2])
        }
        for (const name of ["EInput", "EAutocomplete", "EDatePicker", "EMultiColumnSelect"]) {
            const field = exampleCatalog.documentation(name).properties.find(function(prop) {
                return prop.name === "clearableWhenReadOnly"
            })
            verify(!!field, name)
            compare(field.defaultValue, name === "EInput" || name === "EAutocomplete" ? "false" : "true")
        }
    }

    height: 820
    width: 1040
    visible: true
    when: windowShown
    name: "DesktopGallery"

    Item {
        id: sourceHost

        width: 640
        height: 480
    }
    Component {
        id: toolbarComponent

        EToolBar {
            width: 420
        }
    }
    Component {
        id: treeLoader

        Loader {
            width: 480
            height: 260
            sourceComponent: ETree {
                model: exampleData.models.ManyNodes
            }
        }
    }
    Component {
        id: tableLoader

        Loader {
            width: 960
            height: 710
            sourceComponent: Gallery.DataExamples {
                selectedComponent: "ETable"
            }
        }
    }
    Component {
        id: sliderDocumentation

        Gallery.ExampleApi {
            componentName: "ESlider"
        }
    }
    Component {
        id: basicPage

        Gallery.BasicExamples {}
    }
    Component {
        id: exampleCard

        Gallery.ExampleCard {
            code: "EText {}"
        }
    }
    Component {
        id: exampleCase

        Gallery.ExampleCase {}
    }
    Component {
        id: overviewComponent

        Gallery.Overview {}
    }
    Component {
        id: appComponent

        Gallery.App {}
    }
    Component {
        id: pendingPage

        Gallery.ExamplePage {
            property alias spacer: gap
            property alias section: preview

            width: 640
            height: 480

            Column {
                width: parent.width

                Item {
                    id: gap

                    height: 1
                    width: parent.width
                }
                Gallery.ExampleSection {
                    id: preview

                    Item {
                        implicitHeight: 80
                    }
                }
            }
        }
    }
}
