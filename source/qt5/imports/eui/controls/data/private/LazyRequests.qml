import QtQuick 2.15

QtObject {
    property var owner

    readonly property var pending: new Map()

    function finish(key) {
        if (pending.delete(key))
            sync()
    }

    function reset() {
        pending.clear()
        owner.loadingKeys = []
    }

    function sync() {
        if (owner.loadingKeys.length !== pending.size)
            owner.loadingKeys = owner.loadingKeys.filter(key => pending.has(key))
    }

    function begin(key) {
        const requests = pending
        const token = {}
        requests.set(key, token)
        owner.loadingKeys = owner.loadingKeys.concat([key])
        return () => requests.get(key) === token
    }

    function clearBranch(entries, index, cache) {
        const parent = entries[index]
        pending.delete(parent.key)
        for (let i = index + 1; i < entries.length && entries[i].level > parent.level; ++i) {
            const key = entries[i].key
            pending.delete(key)
            delete cache[String(key)]
        }
    }

    Component.onDestruction: pending.clear()
}
