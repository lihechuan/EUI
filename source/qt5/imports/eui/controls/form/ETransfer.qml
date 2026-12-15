import EUI 1.0
import EUI.Private 1.0
import "../private" as PrivateControls
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control
    default property alias content: control.resources

    property var data: []
    property var value: []
    property bool draggable: false
    property bool filterable: true
    property var filterMethod: null
    property bool reorderable: false
    property bool validateEvent: true
    property Component leftFooter: null
    property Component rightFooter: null
    property Component optionDelegate: null
    property string targetOrder: "original"
    property var props: ({key: "key", label: "label", disabled: "disabled"})
    property string leftTitle: EControlConfig.textFor(control, "AvailableItems", ELocale.texts)
    property string rightTitle: EControlConfig.textFor(control, "SelectedItems", ELocale.texts)

    readonly property var selectedKeys: {
        const keys = Object.create(null)
        for (let index = 0; index < value.length; ++index)
            keys[keyId(value[index])] = true
        return keys
    }
    readonly property var targetData: {
        const items = effectiveData.filter(function(item) {
            return Boolean(control.selectedKeys[control.keyId(item.key)])
        })
        return targetOrder === "original" ? items : items.sort(function(left, right) {
            return control.value.indexOf(left.key) - control.value.indexOf(right.key)
        })
    }
    readonly property var effectiveData: {
        const rows = []
        if (!Array.isArray(data))
            return rows
        const roles = props || {}
        const seen = Object.create(null)
        for (let index = 0; index < data.length; ++index) {
            const item = data[index]
            if (!item || typeof item !== "object")
                continue
            const key = item[roles.key || "key"]
            if (key === undefined || seen[keyId(key)])
                continue
            seen[keyId(key)] = true
            rows.push({
                key: key,
                label: item[roles.label || "label"],
                disabled: Boolean(item[roles.disabled || "disabled"]),
                raw: item
            })
        }
        return rows
    }

    signal changed(var value)
    signal reordered(bool right)
    signal moved(var value, string direction, var keys)

    function keyId(key) {
        return typeof key + ":" + String(key)
    }

    function finishDrag(right, key, x, y) {
        if (!enabled || !draggable)
            return false
        const source = right ? targetPanel : sourcePanel
        const target = right ? sourcePanel : targetPanel
        const position = source.mapToItem(target, x, y)
        if (position.x >= 0 && position.x <= target.width
            && position.y >= 0 && position.y <= target.height)
            return move([key], !right)
        return false
    }

    function checkKey(key, checked, right) {
        if (!enabled || internal.sides[keyId(key)] !== Boolean(right))
            return
        const keys = (right ? internal.rightChecked : internal.leftChecked).slice(0)
        const position = keys.indexOf(key)
        if (checked && position < 0)
            keys.push(key)
        else if (!checked && position >= 0)
            keys.splice(position, 1)
        if (right)
            internal.rightChecked = keys
        else
            internal.leftChecked = keys
    }

    function moveSelection(right, delta) {
        if (!enabled || !reorderable || (delta !== -1 && delta !== 1))
            return false
        const items = right ? targetData : internal.sourceItems()
        const keys = right ? internal.rightChecked : internal.leftChecked
        const start = delta > 0 ? items.length - 2 : 1
        let moved = false
        for (let index = start; index >= 0 && index < items.length; index -= delta) {
            const next = index + delta
            if (keys.indexOf(items[index].key) >= 0 && keys.indexOf(items[next].key) < 0
                && reorder(right, index, next)) {
                const item = items[index]
                items[index] = items[next]
                items[next] = item
                moved = true
            }
        }
        return moved
    }

    function move(keys, toRight) {
        if (!enabled || !Array.isArray(keys))
            return false
        const moving = Object.create(null)
        const actual = []
        for (let index = 0; index < keys.length; ++index) {
            const id = keyId(keys[index])
            if (internal.sides[id] === !toRight && !moving[id]) {
                actual.push(keys[index])
                moving[id] = true
            }
        }
        if (!actual.length)
            return true
        const remaining = value.filter(function(key) {
            return !moving[control.keyId(key)]
        })
        let next = remaining
        if (toRight)
            next = targetOrder === "unshift" ? actual.concat(remaining) : remaining.concat(actual)
        internal.leftChecked = []
        internal.rightChecked = []
        EValueUtils.setControlValue(control, next)
        moved(value, toRight ? "right" : "left", actual)
        changed(value)
        return true
    }

    function reorder(right, from, to) {
        const items = right ? targetData : internal.sourceItems()
        if (!enabled || !reorderable || from < 0 || to < 0 || from >= items.length || to >= items.length
            || Math.floor(from) !== from || Math.floor(to) !== to
            || items[from].disabled || items[to].disabled || from === to)
            return false
        const order = items.slice()
        order.splice(to, 0, order.splice(from, 1)[0])
        if (right) {
            targetOrder = "push"
            const visible = Object.create(null)
            for (let index = 0; index < order.length; ++index)
                visible[keyId(order[index].key)] = true
            let position = 0
            const updated = value.map(function(key) {
                const id = control.keyId(key)
                if (!visible[id])
                    return key
                visible[id] = false
                return order[position++].key
            })
            EValueUtils.setControlValue(control, updated)
            changed(value)
        } else {
            const updated = data.slice()
            const role = (props || {}).key || "key"
            let position = 0
            for (let index = 0; index < updated.length && position < items.length; ++index) {
                const item = updated[index]
                if (item && item[role] === items[position].key)
                    updated[index] = order[position++].raw
            }
            EValueUtils.setTransferData(control, updated)
        }
        reordered(right)
        return true
    }

    implicitWidth: 520
    implicitHeight: 280
    contentItem: Row {
        spacing: 12

        PrivateControls.TransferPanel {
            id: sourcePanel

            title: control.leftTitle
            draggable: control.draggable
            model: internal.sourceItems()
            filterable: control.filterable
            height: control.availableHeight
            reorderable: control.reorderable
            checkedKeys: internal.leftChecked
            filterMethod: control.filterMethod
            footerComponent: control.leftFooter
            optionDelegate: control.optionDelegate
            width: Math.max(0, (control.availableWidth - 72) / 2)

            onMoveSelection: function(delta) { control.moveSelection(false, delta) }
            onToggled: function(key, checked) { control.checkKey(key, checked, false) }
            onDragFinished: function(key, x, y) { control.finishDrag(false, key, x, y) }
            onAllToggled: function(keys, checked) {
                keys.forEach(function(key) {
                    control.checkKey(key, checked, false)
                })
            }
        }
        Column {
            width: 48
            spacing: 12
            anchors.verticalCenter: parent.verticalCenter

            EButton {
                width: parent.width
                iconSource: EIcons.CHEVRON_RIGHT
                enabled: internal.leftChecked.length > 0

                onClicked: control.move(internal.leftChecked, true)
            }
            EButton {
                width: parent.width
                iconSource: EIcons.CHEVRON_LEFT
                enabled: internal.rightChecked.length > 0

                onClicked: control.move(internal.rightChecked, false)
            }
        }
        PrivateControls.TransferPanel {
            id: targetPanel

            model: control.targetData
            title: control.rightTitle
            draggable: control.draggable
            filterable: control.filterable
            height: control.availableHeight
            reorderable: control.reorderable
            checkedKeys: internal.rightChecked
            filterMethod: control.filterMethod
            footerComponent: control.rightFooter
            optionDelegate: control.optionDelegate
            width: Math.max(0, (control.availableWidth - 72) / 2)

            onMoveSelection: function(delta) { control.moveSelection(true, delta) }
            onToggled: function(key, checked) { control.checkKey(key, checked, true) }
            onDragFinished: function(key, x, y) { control.finishDrag(true, key, x, y) }
            onAllToggled: function(keys, checked) {
                keys.forEach(function(key) {
                    control.checkKey(key, checked, true)
                })
            }
        }
    }

    onValueChanged: if (!Array.isArray(value))
        EValueUtils.setControlValue(control, [])

    QtObject {
        id: internal

        property var leftChecked: []
        property var rightChecked: []

        readonly property var sides: {
            const result = Object.create(null)
            const rows = control.effectiveData
            for (let index = 0; index < rows.length; ++index) {
                const id = control.keyId(rows[index].key)
                if (!rows[index].disabled)
                    result[id] = Boolean(control.selectedKeys[id])
            }
            return result
        }

        function sourceItems() {
            return control.effectiveData.filter(function(item) {
                return !control.selectedKeys[control.keyId(item.key)]
            })
        }

        onSidesChanged: {
            if (leftChecked.length)
                leftChecked = leftChecked.filter(function(key) {
                    return sides[control.keyId(key)] === false
                })
            if (rightChecked.length)
                rightChecked = rightChecked.filter(function(key) {
                    return sides[control.keyId(key)] === true
                })
        }
    }
}
