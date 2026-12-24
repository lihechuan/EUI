import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function cleanup() {
        ETheme.setDark(false)
    }

    function test_fields_data() {
        return [{tag: "input", component: input}, {tag: "area", component: area}, {tag: "spin", component: spin}]
    }

    function test_selectPopup_data() {
        return [{tag: "normal", component: select}, {tag: "search", component: select, filter: true},
            {tag: "tree", component: treeSelect}]
    }

    function readable(item, label) {
        const ink = luminance(label.color)
        const fill = luminance(item.background.color)
        verify((Math.max(ink, fill) + 0.05) / (Math.min(ink, fill) + 0.05) >= 4.5)
    }

    function luminance(color) {
        function linear(value) {
            return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
    }

    function labelFor(item, text) {
        if (item.elide !== undefined && item.text === text)
            return item
        for (let i = 0; i < item.children.length; ++i) {
            const label = labelFor(item.children[i], text)
            if (label)
                return label
        }
        return null
    }

    function test_compactSplit() {
        const item = createTemporaryObject(dropdown, root, {text: "Go", splitButton: true, width: 64})
        verify(waitForRendering(item))
        const label = labelFor(item.contentItem, item.text)
        verify(label.visible && label.width >= label.implicitWidth)
        verify(label.mapToItem(item, label.width, 0).x <= item.width - 28)
    }

    function test_controlFonts_data() {
        return [{tag: "button", component: button}, {tag: "radio", component: radio},
            {tag: "checkbox", component: check}, {tag: "radioButton", component: radioButton},
            {tag: "checkboxButton", component: checkButton}, {tag: "tag", component: tag},
            {tag: "segmented", component: segmented}, {tag: "select", component: select}]
    }

    function test_alertAction() {
        const item = createTemporaryObject(alert, root)
        verify(waitForRendering(item))
        const label = labelFor(item, item.closeText)
        verify(label.visible)
        verify(label.width >= label.implicitWidth)
        verify(label.mapToItem(item, 0, 0).x >= item.width - item.rightPadding)
        mouseClick(label, label.width / 2, label.height / 2)
        verify(!item.visible)
    }

    function test_largeBreadcrumb() {
        const item = createTemporaryObject(crumbs, root)
        item.font.pixelSize = 32
        verify(waitForRendering(item))
        const first = labelFor(item, item.model[0])
        const last = labelFor(item, item.model[1])
        fuzzyCompare(first.mapToItem(item, 0, first.height / 2).y, item.height / 2, 1)
        fuzzyCompare(last.mapToItem(item, 0, last.height / 2).y, item.height / 2, 1)
    }

    function test_warningButton() {
        const item = createTemporaryObject(button, root, {styleType: EStyle.Warning})
        const label = labelFor(item.contentItem, item.text)
        for (const dark of [false, true]) {
            ETheme.setDark(dark)
            mouseMove(root, 540, 220)
            readable(item, label)
            mouseMove(item, 12, 16)
            readable(item, label)
            mousePress(item, 12, 16)
            readable(item, label)
            mouseRelease(item, 12, 16)
        }
    }

    function test_body() {
        const body = createTemporaryObject(typography, root)
        const copy = createTemporaryObject(copyable, root)
        compare(copy.font.pixelSize, body.font.pixelSize)
        compare(copy.font.family, body.font.family)
        body.size = EStyle.Small
        compare(body.font.pixelSize, EDefaultConfig.controlFontPixelSize(body.size))
        body.font.pixelSize = 22
        body.level = 2
        compare(body.font.pixelSize, 22)
    }

    function test_selectEmpty() {
        const item = createTemporaryObject(select, root, {model: [], width: 320})
        item.font.pixelSize = 40
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        const list = findChild(item.popup.contentItem, "selectOptionList")
        const message = labelFor(list, item.noDataText)
        compare(message.font.pixelSize, 40)
        verify(list.height >= message.implicitHeight)
        item.popup.close()
        tryCompare(item.popup, "visible", false)
    }

    function test_headings() {
        const item = createTemporaryObject(typography, root)
        const bodySize = item.font.pixelSize
        let previous = Infinity
        for (let i = 1; i <= 6; ++i) {
            item.level = i
            verify(item.font.bold)
            verify(item.font.pixelSize < previous && item.font.pixelSize > bodySize)
            previous = item.font.pixelSize
        }
        item.level = 7
        compare(item.font.pixelSize, previous)
        item.level = -1
        compare(item.font.pixelSize, bodySize)
        verify(!item.font.bold)
    }

    function test_largeButton() {
        const item = createTemporaryObject(button, root, {text: "A", circle: true})
        item.font.pixelSize = 36
        verify(waitForRendering(item))
        compare(item.width, item.height)
        item.text = ""
        item.iconSize = 44
        item.iconSource = EIcons.CIRCLE_CHECK_FILL
        verify(waitForRendering(item))
        compare(item.width, item.height)
        verify(item.availableHeight >= item.iconSize)
        item.circle = false
        verify(item.availableHeight >= item.iconSize)
    }

    function test_compactButton() {
        const item = createTemporaryObject(button, root)
        for (const entry of [{width: 32, text: "19"}, {width: 24, text: "+"}, {width: 24, text: "−"}]) {
            item.width = entry.width
            item.text = entry.text
            verify(waitForRendering(item))
            const label = labelFor(item.contentItem, entry.text)
            verify(label.visible)
            verify(label.width >= label.implicitWidth)
            fuzzyCompare(label.mapToItem(item, label.width / 2, 0).x, item.width / 2, 0.5)
        }
    }

    function test_oversizedIcon() {
        const item = createTemporaryObject(button, root, {width: 64, text: "Go", iconComponent: icon})
        const glyph = findChild(item, "customIcon")
        const label = labelFor(item.contentItem, item.text)
        glyph.width = 80
        verify(waitForRendering(item))
        verify(!glyph.visible)
        verify(label.visible && label.width >= label.implicitWidth)
        item.width = item.implicitWidth
        verify(waitForRendering(item))
        verify(glyph.visible && label.visible)
    }

    function test_selectTags() {
        const item = createTemporaryObject(select, root, {multiple: true, collapseTags: true, width: 320})
        item.value = ["First", "Second"]
        const first = labelFor(item.contentItem, "First")
        const count = labelFor(item.contentItem, "+1")
        compare(first.font.pixelSize, EDefaultConfig.controlFontPixelSize(EStyle.Small))
        item.font.pixelSize = 26
        compare(first.font.pixelSize, 26)
        compare(count.font.pixelSize, 26)
        tryVerify(function() { return item.height >= first.implicitHeight })
    }

    function test_gradientElision() {
        const item = createTemporaryObject(gradient, root)
        const full = item.text
        const metrics = createTemporaryObject(measure, root, {font: item.font, text: full,
            elideWidth: item.width})
        verify(metrics.elidedText !== full)
        for (const clamp of [0, 1]) {
            item.truncated = !clamp
            item.lineClamp = clamp
            item.text = full
            verify(waitForRendering(item))
            tryCompare(item, "color", Qt.rgba(0, 0, 0, 0))
            const rendered = grabImage(item)
            item.text = metrics.elidedText
            verify(waitForRendering(item))
            verify(rendered.equals(grabImage(item)))
        }
    }

    function test_plainTag() {
        const item = createTemporaryObject(tag, root, {effect: "plain", checkable: true})
        const label = labelFor(item.contentItem, item.text)
        for (const dark of [false, true]) {
            ETheme.setDark(dark)
            item.styleType = EStyle.Primary
            readable(item, label)
            mouseClick(item)
            verify(item.checked)
            for (const style of [EStyle.Primary, EStyle.Success, EStyle.Warning, EStyle.Danger, EStyle.Info]) {
                item.styleType = style
                compare(item.background.color, EPaletteManager.ThemePalette.fetchColorForStyle(style))
                readable(item, label)
            }
            mouseClick(item)
            verify(!item.checked)
        }
    }

    function test_splitButton() {
        const item = createTemporaryObject(dropdown, root)
        compare(item.iconSource, EIcons.CHEVRON_DOWN)
        item.splitButton = true
        verify(waitForRendering(item))
        compare(item.iconSource, 0)
        const label = labelFor(item.contentItem, item.text)
        item.width = item.implicitWidth - 20
        verify(waitForRendering(item))
        verify(label.mapToItem(item, label.width, 0).x <= item.width - item.rightPadding + 1)
        mouseClick(item, 12, item.height / 2)
        verify(!item.menu.visible)
        mouseClick(item, item.width - 14, item.height / 2)
        tryCompare(item.menu, "opened", true)
        item.menu.close()
        tryCompare(item.menu, "visible", false)
        item.iconSource = EIcons.PLUS
        item.splitButton = false
        compare(item.iconSource, EIcons.PLUS)
    }

    function test_alertWidth() {
        const item = createTemporaryObject(alert, root, {width: 260, title: "Export_operation_completed"})
        const action = labelFor(item, item.closeText)
        const title = labelFor(item, item.title)
        verify(waitForRendering(item))
        verify(title.mapToItem(item, title.contentWidth, 0).x <= action.mapToItem(item, 0, 0).x)
        item.title = "已保存"
        item.width = 160
        item.closeText = "我已经阅读并确认关闭本条提示"
        verify(waitForRendering(item))
        verify(title.width > 0 && action.width > 0)
        verify(action.mapToItem(item, 0, 0).x >= 0)
        verify(action.mapToItem(item, action.width, 0).x <= item.width)
        verify(action.mapToItem(item, 0, 0).y >= title.mapToItem(item, 0, title.height).y)
        mouseClick(action, action.width / 2, action.height / 2)
        verify(!item.visible)
    }

    function test_controlFonts(data) {
        const item = createTemporaryObject(data.component, root)
        verify(waitForItemPolished(item))
        const label = labelFor(item.contentItem, "项目 Project")
        verify(label !== null)
        for (const size of [EStyle.Small, EStyle.Large, EStyle.Medium]) {
            item.size = size
            compare(label.font.pixelSize, EDefaultConfig.controlFontPixelSize(size))
        }
        item.font = Qt.font({family: EDefaultConfig.secondaryFontFamily, pixelSize: 28, italic: true,
            letterSpacing: 1.5})
        verify(waitForItemPolished(item))
        compare(label.font.family, item.font.family)
        compare(label.font.pixelSize, 28)
        verify(label.font.italic)
        fuzzyCompare(label.font.letterSpacing, 1.5, 0.01)
        verify(item.implicitHeight >= label.implicitHeight)
        item.font.pixelSize = 16
        compare(label.font.pixelSize, 16)
    }

    function test_buttonSpacing() {
        const item = createTemporaryObject(button, root, {paddingSpacing: 9, iconComponent: icon})
        const label = labelFor(item.contentItem, item.text)
        for (const left of [true, false]) {
            item.leftIcon = left
            verify(waitForRendering(item))
            const glyph = findChild(item, "customIcon")
            verify(glyph !== null)
            const start = label.mapToItem(item, label.leftPadding, 0).x
            const iconStart = glyph.mapToItem(item, 0, 0).x
            const gap = left ? start - iconStart - glyph.width : iconStart - start - label.contentWidth
            fuzzyCompare(gap, item.paddingSpacing, 0.5)
            const natural = item.implicitWidth
            item.width = 108
            verify(waitForRendering(item))
            verify(label.mapToItem(item, 0, 0).x >= item.leftPadding - 1)
            verify(label.mapToItem(item, label.width, 0).x <= item.width - item.rightPadding + 1)
            compare(label.elide, Text.ElideRight)
            compare(item.implicitWidth, natural)
            item.width = natural
        }
    }

    function test_palette() {
        const panel = createTemporaryObject(rectangle, root)
        const label = createTemporaryObject(typography, root)
        const badge = createTemporaryObject(tag, root)
        const palette = EPaletteManager.ThemePalette
        for (const dark of [false, true]) {
            ETheme.setDark(dark)
            compare(label.color, palette.textPrimary(dark))
            compare(panel.border.color, palette.borderDefault(dark))
            const surface = luminance(palette.surfaceComponent(dark))
            let previous = Infinity
            for (const color of [palette.textPrimary(dark), palette.textRegular(dark), palette.textSecondary(dark)]) {
                const tone = luminance(color)
                const ratio = (Math.max(tone, surface) + 0.05) / (Math.min(tone, surface) + 0.05)
                verify(ratio >= 4.5 && ratio < previous)
                previous = ratio
            }
            for (const style of [EStyle.Primary, EStyle.Success, EStyle.Warning, EStyle.Danger, EStyle.Info]) {
                badge.styleType = style
                readable(badge, labelFor(badge.contentItem, badge.text))
            }
        }
    }

    function test_selectPopup(data) {
        const item = createTemporaryObject(data.component, root, {width: 320, filterable: !!data.filter})
        item.currentIndex = 1
        item.popup.open()
        tryCompare(item.popup, "opened", true)
        const list = findChild(item.popup.contentItem, "selectOptionList")
        tryVerify(function() { return !!list.itemAtIndex(1) })
        const normal = labelFor(list.itemAtIndex(0), "First")
        const selected = labelFor(list.itemAtIndex(1), "Second")
        verify(normal && selected)
        verify(selected.font.bold)
        item.font = Qt.font({family: EDefaultConfig.secondaryFontFamily, pixelSize: 28, italic: true,
            weight: Font.DemiBold})
        compare(selected.font.pixelSize, 28)
        compare(normal.font.weight, item.font.weight)
        verify(selected.font.bold)
        compare(selected.font.family, item.font.family)
        verify(selected.font.italic)
        tryVerify(function() { return selected.height >= selected.implicitHeight && selected.width > 0 })
        if (data.filter)
            compare(findChild(item.popup.contentItem, "selectSearchInput").font.pixelSize, item.font.pixelSize)
        item.popup.close()
        tryCompare(item.popup, "visible", false)
    }

    function test_fields(data) {
        const item = createTemporaryObject(data.component, root, {size: EStyle.Small})
        const editor = data.component === spin ? item.contentItem : item
        verify(editor.height >= editor.contentHeight)
        item.font.pixelSize = 28
        verify(waitForItemPolished(item))
        verify(editor.height >= editor.contentHeight)
        const palette = EPaletteManager.ThemePalette
        for (const dark of [false, true]) {
            ETheme.setDark(dark)
            item.enabled = true
            compare(item.background.color, palette.surfaceComponent(dark))
            compare(item.background.radius, 4)
            if (item.placeholderTextColor !== undefined)
                compare(item.placeholderTextColor, palette.textSecondary(dark))
            item.validationState = EValidationState.Error
            compare(item.background.border.color, EPaletteManager.StatePalette.validationColor(item.validationState))
            item.enabled = false
            compare(editor.color, palette.textDisabled(dark))
            compare(item.background.color, palette.surfaceDisabled(dark))
            compare(item.background.border.color, palette.borderDisabled(dark))
            if (item.placeholderTextColor !== undefined)
                compare(item.placeholderTextColor, palette.textDisabled(dark))
        }
    }

    width: 720
    height: 320
    visible: true
    when: windowShown
    name: "Typography"

    Component {
        id: crumbs

        EBreadcrumb { model: ["首页", "文档"] }
    }
    Component {
        id: measure

        TextMetrics { elide: Text.ElideRight }
    }
    Component {
        id: gradient

        EText {
            height: 32
            width: 178
            font.pixelSize: 20
            textFormat: Text.PlainText
            gradientColors: ["#c32045", "#2153df"]
            text: "Monthly status report — December 2026"
        }
    }
    Component {
        id: typography

        ETypography { text: "项目 Project" }
    }
    Component {
        id: copyable

        ECopyableText { text: "项目 Project" }
    }
    Component {
        id: rectangle

        ERectangle { border.width: 1 }
    }
    Component {
        id: icon

        Rectangle {
            width: 16
            height: 16
            objectName: "customIcon"
        }
    }
    Component {
        id: button

        EButton { text: "项目 Project" }
    }
    Component {
        id: dropdown

        EDropdown {
            text: "项目操作"
            model: ["Edit", "Copy"]
        }
    }
    Component {
        id: alert

        EAlert {
            title: "已保存"
            closeText: "我知道了"
        }
    }
    Component {
        id: radio

        ERadio { text: "项目 Project" }
    }
    Component {
        id: check

        ECheckBox { text: "项目 Project" }
    }
    Component {
        id: radioButton

        ERadioButton { text: "项目 Project" }
    }
    Component {
        id: checkButton

        ECheckBoxButton { text: "项目 Project" }
    }
    Component {
        id: tag

        ETag { text: "项目 Project" }
    }
    Component {
        id: segmented

        ESegmented { model: ["项目 Project", "通知"] }
    }
    Component {
        id: select

        ESelect {
            model: ["First", "Second"]
            placeholderText: "项目 Project"
        }
    }
    Component {
        id: treeSelect

        ETreeSelect {
            data: [{label: "First", value: 1, children: [{label: "Second", value: 2}]}]
        }
    }
    Component {
        id: input

        EInput { text: "项目 Project" }
    }
    Component {
        id: area

        ETextArea { text: "项目 Project" }
    }
    Component {
        id: spin

        ESpinBox { value: 89 }
    }
}
