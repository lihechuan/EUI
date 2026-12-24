import EUI 1.0
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control
    default property alias content: customContent.data

    property int total: 0
    property int pageSize: 10
    property int pagerCount: 7
    property int currentPage: 1
    property string nextText: ""
    property string prevText: ""
    property bool showTotal: true
    property int explicitPageCount: 0
    property bool buttonBackground: true
    property bool hideOnSinglePage: false
    property var pageSizes: [10, 20, 50, 100]
    property string layout: "total, prev, pager, next"
    property int size: EControlConfig.sizeFor(control)

    readonly property var pages: visiblePages()
    readonly property var localizedTexts: ELocale.texts
    readonly property int splitIndex: layoutItems.indexOf("->")
    readonly property int effectivePageSize: Math.max(1, pageSize)
    readonly property var leftItems: splitIndex < 0 ? layoutItems : layoutItems.slice(0, splitIndex)
    readonly property var rightItems: splitIndex < 0 ? []
        : layoutItems.slice(splitIndex + 1).filter(function(item) {
            return item !== "->"
        })
    readonly property int pageCount: explicitPageCount > 0 ? explicitPageCount
        : Math.max(1, Math.ceil(Math.max(0, total) / effectivePageSize))
    readonly property var layoutItems: layout.split(",").map(function(item) {
        return item.trim()
    })
        .filter(function(item) {
            return ["total", "sizes", "prev", "pager", "next", "jumper", "slot", "->"].indexOf(item) >= 0
        })

    signal nextClicked(int page)
    signal currentChange(int page)
    signal sizeChange(int pageSize)
    signal previousClicked(int page)
    signal changed(int page, int pageSize)

    function visiblePages() {
        return EDataUtils.visiblePages(pageCount, currentPage, pagerCount)
    }

    function next() {
        if (!setPage(currentPage + 1))
            return false
        nextClicked(currentPage)
        return true
    }

    function previous() {
        if (!setPage(currentPage - 1))
            return false
        previousClicked(currentPage)
        return true
    }

    function normalizePage() {
        if (!internal.completed)
            return
        const page = Math.max(1, Math.min(pageCount, currentPage))
        if (page !== currentPage)
            EValueUtils.setCurrentPage(control, page)
    }

    function setPage(page) {
        const value = Number(page)
        if (!enabled || !isFinite(value))
            return false
        const next = Math.max(1, Math.min(pageCount, Math.floor(value)))
        if (next === currentPage)
            return false
        EValueUtils.setCurrentPage(control, next)
        currentChange(next)
        changed(currentPage, effectivePageSize)
        return true
    }

    function setPageSize(value) {
        const requested = Number(value)
        if (!enabled
            || !isFinite(requested)
            || requested < 1
            || Math.floor(requested) !== requested
            || requested === pageSize)
            return false
        const previous = currentPage
        EValueUtils.setPageSize(control, requested)
        normalizePage()
        sizeChange(effectivePageSize)
        if (currentPage !== previous)
            currentChange(currentPage)
        changed(currentPage, effectivePageSize)
        return true
    }

    visible: !hideOnSinglePage || pageCount > 1
    font.pixelSize: EDefaultConfig.controlFontPixelSize(size)
    implicitWidth: internal.fullWidth + leftPadding + rightPadding
    implicitHeight: Math.max(EDefaultConfig.controlHeight(size), Math.ceil(metrics.height) + 4)
    contentItem: Item {
        Row {
            id: leftButtons

            spacing: 6
            objectName: "paginationLeft"

            Repeater {
                delegate: layoutPart
                model: control.leftItems
            }
        }
        Row {
            id: rightButtons

            spacing: 6
            objectName: "paginationRight"
            x: Math.max(leftButtons.width > 0 ? leftButtons.width + 16 : 0, parent.width - width)

            Repeater {
                delegate: layoutPart
                model: control.rightItems
            }
        }
    }

    onPageCountChanged: normalizePage()
    onCurrentPageChanged: normalizePage()
    Component.onCompleted: {
        internal.completed = true
        normalizePage()
    }

    FontMetrics {
        id: metrics

        font.bold: true
        font.family: control.font.family
        font.pixelSize: control.font.pixelSize
    }
    QtObject {
        id: internal

        property bool completed: false

        readonly property real fullWidth: partsWidth([])
        readonly property real withoutJumper: partsWidth(["jumper"])
        readonly property real withoutSizes: partsWidth(["jumper", "sizes"])
        readonly property bool compact: control.availableWidth < buttonsWidth
        readonly property real pageLimit: compactSpace - actionLimit * directions
        readonly property real buttonsWidth: partsWidth(["jumper", "sizes", "total"])
        readonly property real compactSpace: Math.max(0, control.availableWidth
            - partsWidth(["total", "sizes", "jumper"], true))
        readonly property int directions: control.layoutItems.filter(function(part) {
            return part === "next" || part === "prev"
        }).length
        readonly property bool arrowsOnly: compact && (buttonWidth(control.prevText) > actionLimit
            || buttonWidth(control.nextText) > actionLimit)
        readonly property real actionLimit: {
            const page = control.layoutItems.indexOf("pager") < 0 ? 0 : buttonWidth(String(control.currentPage))
            return Math.max(Math.min(20, Math.floor(compactSpace / 4)),
                Math.floor((compactSpace - page) / Math.max(1, directions)))
        }

        function buttonWidth(text) {
            return Math.max(32, Math.ceil(metrics.advanceWidth(text)) + 8)
        }

        function partsWidth(skip, spacingOnly) {
            const left = rowWidth(leftButtons, skip, spacingOnly)
            const right = rowWidth(rightButtons, skip, spacingOnly)
            return Math.max(0, left) + Math.max(0, right) + (left >= 0 && right >= 0 ? 16 : 0)
        }

        function showPart(part) {
            if (part === "total" && !control.showTotal)
                return false
            if (part === "jumper")
                return control.availableWidth >= fullWidth
            if (part === "sizes")
                return control.availableWidth >= withoutJumper
            return part !== "total" || control.availableWidth >= withoutSizes
        }

        function rowWidth(row, skip, spacingOnly) {
            let width = -row.spacing
            for (let index = 0; index < row.children.length; ++index) {
                const item = row.children[index]
                if (!item.part || skip.indexOf(item.part) >= 0 || (item.part === "total" && !control.showTotal))
                    continue
                width += row.spacing
                if (item.part === "prev" || item.part === "next" || item.part === "pager") {
                    if (!spacingOnly && item.item)
                        width += item.item.fullWidth
                } else
                    width += item.width
            }
            return width
        }
    }
    Item {
        id: customContent

        visible: true
    }
    Component {
        id: layoutPart

        Loader {
            readonly property string part: modelData

            height: control.implicitHeight
            visible: internal.showPart(part)
            sourceComponent: part === "total" ? totalPart : part === "sizes" ? sizePart
                : part === "prev" || part === "next" ? directionPart
                : part === "pager" ? pagerPart : part === "jumper" ? jumpPart : slotPart
        }
    }
    Component {
        id: totalPart

        EText {
            font: control.font
            visible: control.showTotal
            height: control.implicitHeight
            verticalAlignment: Text.AlignVCenter
            color: EPaletteManager.ThemePalette.textRegular(ETheme.dark)
            text: control ? EControlConfig.textFor(
                control,
                "Total1Items",
                control.localizedTexts
            ).arg(Math.max(0, control.total)) : ""
        }
    }
    Component {
        id: directionPart

        EButton {
            readonly property bool previous: parent && parent.part === "prev"
            readonly property real fullWidth: internal.buttonWidth(label || glyph)
            readonly property string label: previous ? control.prevText : control.nextText
            readonly property string glyph: EControlConfig.textFor(control,
                previous ? "PreviousGlyph" : "NextGlyph", control.localizedTexts)

            size: control.size
            textButton: !control.buttonBackground
            font.pixelSize: control.font.pixelSize
            text: label && !internal.arrowsOnly ? label : glyph
            objectName: previous ? "paginationPrevious" : "paginationNext"
            implicitWidth: text === glyph ? internal.buttonWidth(glyph) : fullWidth
            enabled: previous ? control.currentPage > 1 : control.currentPage < control.pageCount
            width: internal.compact ? Math.min(implicitWidth, internal.actionLimit) : implicitWidth
            Accessible.name: label || EControlConfig.textFor(control,
                previous ? "PreviousPage" : "NextPage", control.localizedTexts)

            onClicked: previous ? control.previous() : control.next()
        }
    }
    Component {
        id: pagerPart

        Row {
            id: pageRow

            readonly property real fullWidth: {
                let width = 0
                for (let i = 0; i < children.length; ++i) {
                    if (children[i] !== pageItems)
                        width += children[i].implicitWidth + spacing
                }
                return Math.max(0, width - spacing)
            }

            spacing: 6

            Repeater {
                id: pageItems

                model: control.pages

                EButton {
                    size: control.size
                    enabled: modelData > 0
                    implicitWidth: internal.buttonWidth(text)
                    visible: !internal.compact || modelData === control.currentPage
                    textButton: !control.buttonBackground && modelData !== control.currentPage
                    styleType: modelData === control.currentPage ? EStyle.Primary : EStyle.Default
                    width: internal.compact ? Math.min(implicitWidth, internal.pageLimit) : implicitWidth
                    text: modelData === 0 && control ? EControlConfig.textFor(control, "EllipsisGlyph", control.localizedTexts)
                        : String(modelData)
                    font.pixelSize: width >= implicitWidth ? control.font.pixelSize
                        : Math.max(10, Math.floor(control.font.pixelSize * (width - 8) / (implicitWidth - 8)))

                    onClicked: control.setPage(modelData)
                }
            }
        }
    }
    Component {
        id: sizePart

        ESelect {
            size: control.size
            model: control.pageSizes
            objectName: "paginationSizes"
            font.pixelSize: control.font.pixelSize
            currentIndex: Array.isArray(control.pageSizes) ? control.pageSizes.indexOf(control.pageSize) : -1
            width: Math.max(108, Math.ceil(metrics.advanceWidth(currentText)) + leftPadding + rightPadding + 4)

            onActivated: function(index) {
                control.setPageSize(control.pageSizes[index])
            }
        }
    }
    Component {
        id: jumpPart

        ESpinBox {
            from: 1
            editable: true
            size: control.size
            to: control.pageCount
            value: control.currentPage
            objectName: "paginationJumper"
            font.pixelSize: control.font.pixelSize
            width: Math.max(116, Math.ceil(metrics.advanceWidth(String(control.pageCount))) + leftPadding + rightPadding + 4)

            onValueModified: control.setPage(value)
        }
    }
    Component {
        id: slotPart

        Item {
            implicitWidth: customContent.childrenRect.width
            implicitHeight: customContent.childrenRect.height

            Component.onCompleted: customContent.parent = this
        }
    }
}
