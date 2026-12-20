import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function branch(id) {
        return { id: id, label: id, hasChildren: true }
    }

    function test_replaceBranch_data() {
        return [{ tag: "table", tree: false }, { tag: "tree", tree: true }]
    }

    function test_tableRetry_data() {
        return [{ tag: "exception" }, { tag: "rejection" }, { tag: "invalid" }]
    }

    function request(control, tree, key) {
        return tree ? control.loadNode(key) : control.toggleRowExpansion(key, true)
    }

    function keys(control, tree) {
        return tree ? control.allNodes.map(entry => entry.key) : control.allRows.map(entry => entry.row.id)
    }

    function make(tree, model) {
        const control = createTemporaryObject(tree ? treeComponent : tableComponent, testCase, { model: model })
        verify(control !== null)
        return control
    }

    function capture(control, tree, requests) {
        control.load = tree
            ? (node, resolve, reject) => requests.push({ resolve: resolve, reject: reject })
            : (row, entry, resolve) => requests.push({ resolve: resolve })
    }

    function test_staleResponse_data() {
        return [{ tag: "table model", tree: false }, { tag: "tree model", tree: true },
            { tag: "tree reject", tree: true, reject: true },
            { tag: "table loader", tree: false, loader: true }, { tag: "tree loader", tree: true, loader: true }]
    }

    function test_treeSelection_data() {
        return [{ tag: "uncheck", initial: true, selected: false, strict: false },
            { tag: "strict", initial: true, selected: true, strict: true },
            { tag: "linked", initial: true, selected: true, strict: false },
            { tag: "late", initial: false, selected: true, strict: false }]
    }

    function test_lateReplyAfterDestruction() {
        const requests = []
        for (const tree of [false, true]) {
            const control = make(tree, [branch("a")])
            capture(control, tree, requests)
            verify(request(control, tree, "a"))
            control.destroy()
        }
        wait(0)
        compare(requests.length, 2)
        for (const response of requests)
            response.resolve([branch("late")])
    }

    function test_treeRootAndInvalidKeys() {
        const tree = make(true, [branch("a")])
        const requests = []
        capture(tree, true, requests)
        verify(!tree.loadNode("missing"))
        compare(requests.length, 0)
        compare(keys(tree, true), ["a"])
        verify(tree.loadNode(null))
        verify(tree.isLoading(null))
        requests[0].resolve([{ id: "leaf", isLeaf: true }, { id: "disabled", disabled: true }])
        verify(!tree.loadNode("leaf"))
        verify(!tree.loadNode("disabled"))
        compare(keys(tree, true), ["leaf", "disabled"])
        compare(requests.length, 1)
    }

    function test_treeSelection(data) {
        const tree = make(true, [branch("a")])
        const requests = []
        capture(tree, true, requests)
        tree.checkStrictly = data.strict
        tree.setChecked("a", data.initial)
        verify(tree.loadNode("a"))
        if (data.initial !== data.selected)
            tree.setChecked("a", data.selected)
        let changes = 0
        tree.checkedKeysChanged.connect(() => ++changes)
        requests[0].resolve([{ id: "child", isLeaf: true }])
        const linked = data.selected && !data.strict
        compare(tree.isChecked("a"), data.selected)
        compare(tree.isChecked("child"), linked)
        compare(tree.checkedKeys, tree.getCheckedKeys())
        compare(changes, linked ? 1 : 0)
    }

    function test_tableRetry(data) {
        const table = make(false, [branch("a")])
        const errors = []
        let calls = 0
        table.operationFailed.connect((action, error) => errors.push(action))
        table.load = (row, entry, resolve) => {
            if (++calls > 1) {
                resolve([branch("first")])
                return [branch("duplicate")]
            }
            if (data.tag === "exception")
                throw new Error("offline")
            if (data.tag === "rejection")
                return Promise.reject(new Error("offline"))
            resolve(null)
        }
        table.toggleRowExpansion("a", true)
        tryVerify(() => table.loadingKeys.length === 0)
        compare(errors, ["load"])
        table.toggleRowExpansion("a", false)
        table.toggleRowExpansion("a", true)
        compare(calls, 2)
        compare(keys(table, false), ["a", "first"])
    }

    function test_staleResponse(data) {
        const tree = data.tree
        const control = make(tree, [branch("a")])
        const requests = []
        const errors = []
        if (tree)
            control.loadFailed.connect((node, error) => errors.push(error))
        else
            control.operationFailed.connect((action, error) => errors.push(error))
        capture(control, tree, requests)
        verify(request(control, tree, "a"))
        if (data.loader)
            capture(control, tree, requests)
        else
            control.model = [branch("a")]
        compare(control.loadingKeys, [])
        verify(request(control, tree, "a"))
        if (data.reject)
            requests[0].reject("stale")
        else
            requests[0].resolve([branch("stale")])
        compare(errors, [])
        compare(control.loadingKeys, ["a"])
        request(control, tree, "a")
        compare(requests.length, 2)
        requests[1].resolve([branch("fresh")])
        compare(keys(control, tree), ["a", "fresh"])
    }

    function test_replaceBranch(data) {
        const tree = data.tree
        const parent = { id: "parent", children: [branch("a")] }
        const control = make(tree, [parent, branch("b")])
        const requests = []
        capture(control, tree, requests)
        verify(tree ? control.setExpanded("parent", true) : control.toggleRowExpansion("parent", true))
        compare(requests.length, 0)
        verify(request(control, tree, "a"))
        verify(request(control, tree, "b"))
        verify(control.updateKeyChildren("parent", [branch("a")]))
        compare(control.loadingKeys, ["b"])
        verify(request(control, tree, "a"))
        compare(requests.length, 3)
        requests[0].resolve([branch("stale")])
        requests[1].resolve([branch("other")])
        compare(control.loadingKeys, ["a"])
        requests[2].resolve([branch("fresh")])
        requests[2].resolve([branch("duplicate")])
        compare(keys(control, tree), ["parent", "a", "fresh", "b", "other"])
        verify(control.updateKeyChildren("parent", [branch("a")]))
        compare(keys(control, tree), ["parent", "a", "b", "other"])
        verify(control.updateKeyChildren("a", []))
        request(control, tree, "a")
        compare(requests.length, 3)
    }

    name: "LazyRows"
    when: windowShown

    Component {
        id: treeComponent

        ETree {
            lazy: true
        }
    }
    Component {
        id: tableComponent

        ETable {
            lazy: true
            rowKey: "id"
            columns: [{ prop: "id" }]
        }
    }
}
