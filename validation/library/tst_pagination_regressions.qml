import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function table(count) {
        const rows = []
        for (let id = 0; id < count; ++id)
            rows.push({id: id, group: id < 6 ? "A" : "B"})
        return createTemporaryObject(component, root, {model: rows})
    }

    function test_invalidPage() {
        const item = table(1)
        item.currentPage = 3
        item.model = [{id: 2}, {id: 3}]
        compare(item.currentPage, 1)
        compare(item.displayRows.length, 2)
        compare(findChild(item, "tablePagination").currentPage, 1)
        item.currentPage = -1
        compare(item.currentPage, 1)
    }

    function test_filter() {
        const item = table(27)
        const footer = findChild(item, "tablePagination")
        verify(footer.setPage(3))
        compare(item.displayRows.length, 7)
        item.setFilter("group", ["A"])
        compare(item.currentPage, 1)
        compare(footer.currentPage, 1)
        compare(item.displayRows.length, 6)
    }

    function test_reentrantQuery() {
        const item = table(1)
        item.proxyConfig = {query: function() { return [{id: 3}] }}
        item.loadingChanged.connect(function() {
            if (!item.loading) {
                item.proxyConfig = {}
                item.model = [{id: 2}]
            }
        })
        item.commitProxy()
        tryCompare(item, "loading", false)
        compare(item.model[0].id, 2)
    }

    function test_wideNumbers() {
        const item = createTemporaryObject(boundPager, root, {total: 300000, page: 18052})
        for (const width of [260, 320, 480, 640, 900]) {
            item.width = width
            verify(waitForRendering(item))
            const row = findChild(item, "paginationLeft")
            verify(row.width <= width)
            compare(item.currentPage, 18052)
        }
    }

    function test_saveDuringValidation() {
        const item = table(1)
        let calls = 0
        let success = null
        item.proxyConfig = {save: function() { ++calls }}
        item.commitProxy("save").then(function(result) { success = result })
        item.proxyConfig = {}
        tryVerify(function() { return success !== null })
        verify(!success)
        compare(calls, 0)
        verify(!item.loading)
    }

    function test_pagerWidth() {
        const item = table(180)
        const pager = findChild(item, "tablePagination")
        for (const width of [639, 640, 700, 820]) {
            item.width = width
            verify(waitForRendering(item))
            const row = findChild(pager, "paginationLeft")
            verify(row.mapToItem(item, row.width, 0).x <= width)
        }
        verify(findChild(pager, "paginationJumper").visible)
    }

    function test_pageSize() {
        const item = table(103)
        const footer = findChild(item, "tablePagination")
        verify(footer.setPage(3))
        verify(footer.setPageSize(20))
        compare(item.currentPage, 1)
        compare(footer.currentPage, 1)
        item.pageSize = 50
        item.currentPage = 2
        compare(footer.pageSize, 50)
        compare(footer.currentPage, 2)
        compare(item.displayRows[0].row.id, 50)
    }

    function test_externalBindings() {
        const pager = createTemporaryObject(boundPager, root)
        verify(pager.setPage(3))
        compare(pager.currentPage, 3)
        pager.page = 4
        compare(pager.currentPage, 4)
        verify(pager.setPageSize(20))
        compare(pager.pageSize, 20)
        pager.amount = 50
        compare(pager.pageSize, 50)
        pager.total = 10
        compare(pager.currentPage, 1)
        pager.total = 300
        pager.page = 5
        compare(pager.currentPage, 5)
    }

    function test_proxyChange() {
        const item = table(1)
        let reply
        item.proxyConfig = {query: function() { return new Promise(function(resolve) { reply = resolve }) }}
        let success = null
        item.commitProxy("query").then(function(result) { success = result })
        verify(item.loading)
        item.proxyConfig = {}
        reply({rows: [{id: 15}], total: 1})
        tryVerify(function() { return success !== null })
        verify(!success)
        verify(!item.loading)
        compare(item.model[0].id, 0)
    }

    function test_proxyBindings() {
        const item = table(1)
        item.model = Qt.binding(function() { return item.rows })
        item.loading = Qt.binding(function() { return item.busy })
        item.busy = true
        item.proxyConfig = {query: function() { return [{id: 3}] }}
        verify(item.loading)
        item.busy = false
        item.commitProxy()
        tryCompare(item, "loading", false)
        compare(item.model[0].id, 3)
        item.busy = true
        item.rows = [{id: 4}]
        compare(item.model[0].id, 4)
        verify(item.loading)
    }

    function test_lateSave() {
        let reply
        let saved = null
        const item = component.createObject(root)
        item.proxyConfig = {save: function() { return new Promise(function(done) { reply = done }) }}
        item.commitProxy("save").then(function(result) { saved = result }, function(error) { saved = String(error) })
        tryVerify(function() { return typeof reply === "function" })
        item.destroy()
        wait(0)
        reply(true)
        tryVerify(function() { return saved !== null })
        compare(saved, false)
    }

    function test_boundTable() {
        const item = table(350)
        const pager = findChild(item, "tablePagination")
        item.currentPage = Qt.binding(function() { return item.page })
        item.pageSize = Qt.binding(function() { return item.amount })
        verify(pager.setPage(3))
        compare(item.currentPage, 3)
        item.page = 4
        compare(pager.currentPage, 4)
        verify(pager.setPageSize(20))
        compare(item.currentPage, 1)
        item.amount = 50
        item.page = 5
        compare(pager.pageSize, 50)
        compare(pager.currentPage, 5)
        compare(item.displayRows[0].row.id, 200)
    }

    function test_pendingSave() {
        const item = table(1)
        let save
        let query
        let success = null
        item.proxyConfig = {save: function() { return new Promise(function(done) { save = done }) }}
        item.commitProxy("save").then(function(result) { success = result })
        tryVerify(function() { return typeof save === "function" })
        item.proxyConfig = {query: function() { return new Promise(function(done) { query = done }) }}
        item.commitProxy()
        save(true)
        tryVerify(function() { return success !== null })
        verify(!success)
        verify(item.loading)
        query([{id: 4}])
        tryCompare(item, "loading", false)
        compare(item.model[0].id, 4)
    }

    function test_splitLayout() {
        const pager = createTemporaryObject(boundPager, root, {total: 300000, page: 18052})
        for (const layout of ["total, sizes, prev, pager, next, ->, jumper", "total, ->, prev, pager, next"]) {
            pager.layout = layout
            const left = findChild(pager, "paginationLeft")
            const right = findChild(pager, "paginationRight")
            for (const width of [1040, 460, 160, 640, 1040]) {
                pager.width = width
                verify(waitForRendering(pager))
                verify(left.width <= width)
                if (right.width > 0) {
                    verify(right.x >= left.width)
                    fuzzyCompare(right.x + right.width, width, 0.5)
                }
                compare(pager.currentPage, 18052)
            }
            verify(right.width > 0)
        }
    }

    function test_compactButtons() {
        const item = createTemporaryObject(boundPager, root, {
            page: 13521, total: 1000000, prevText: "上一页 Previous", nextText: "下一页 Next"
        })
        const previous = findChild(item, "paginationPrevious")
        const next = findChild(item, "paginationNext")
        for (const pixels of [14, 24, 34]) {
            item.font.pixelSize = pixels
            for (const width of [460, 160, 128, 96]) {
                item.width = width
                verify(waitForRendering(item))
                compare(previous.font.pixelSize, pixels)
                verify(previous.implicitHeight <= item.height)
                verify(findChild(item, "paginationLeft").width <= width)
                compare(previous.text === item.prevText, next.text === item.nextText)
            }
            mouseClick(next)
            compare(item.currentPage, 13522)
            mouseClick(previous)
            compare(item.currentPage, 13521)
            item.width = item.implicitWidth
            verify(waitForRendering(item))
            compare(previous.text, item.prevText)
            compare(next.text, item.nextText)
        }
    }

    width: 860
    height: 480
    visible: true
    when: windowShown
    name: "PaginationRegressions"

    Component {
        id: boundPager

        EPagination {
            property int page: 1
            property int amount: 10

            total: 300
            pageSize: amount
            currentPage: page
            layout: "total, sizes, prev, pager, next, jumper"
        }
    }
    Component {
        id: component

        ETable {
            property int page: 1
            property int amount: 10
            property bool busy: false
            property var rows: [{id: 1}]

            width: 820
            height: 400
            rowKey: "id"
            pagination: true
            columns: [{prop: "id"}, {prop: "group", filters: [{text: "A", value: "A"}]}]
        }
    }
}
