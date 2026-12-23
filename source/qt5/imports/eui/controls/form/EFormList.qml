import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property int max: 0
    property int min: 0
    property var model: []
    property bool addable: true
    property bool movable: true
    property var createItem: null
    property bool removable: true
    property alias modelValue: control.model
    property string addText: ELocale.texts.Add
    property Component itemDelegate: defaultEditor

    readonly property int itemCount: Array.isArray(model) ? model.length : 0
    readonly property bool canAdd: enabled && addable && (max <= 0 || itemCount < max)
    readonly property bool canRemove: enabled && removable && itemCount > Math.max(0, min)

    signal moved(int from, int to)
    signal added(var item, int index)
    signal edited(int index, var item)
    signal removed(var item, int index)
    signal modelChangedByUser(var model)

    function add(item) {
        return insert(itemCount, item)
    }

    function itemAt(index) {
        const row = repeater.itemAt(index)
        return row ? row.editor : null
    }

    function validIndex(index) {
        return Number.isInteger(index) && index >= 0 && index < itemCount
    }

    function publish(next) {
        state.internalChange = true
        model = next
        state.internalChange = false
        modelChangedByUser(next)
    }

    function remove(index) {
        if (!canRemove || !validIndex(index))
            return false
        const next = model.slice()
        const item = next.splice(index, 1)[0]
        keys.remove(index)
        publish(next)
        removed(item, index)
        return true
    }

    function update(index, item) {
        if (!enabled || !validIndex(index) || item === undefined)
            return false
        const next = model.slice()
        next[index] = item
        repeater.itemAt(index).setItem(item)
        publish(next)
        edited(index, item)
        return true
    }

    function move(from, to) {
        if (!enabled || !movable || !validIndex(from) || !validIndex(to) || from === to)
            return false
        const next = model.slice()
        next.splice(to, 0, next.splice(from, 1)[0])
        keys.move(from, to, 1)
        publish(next)
        moved(from, to)
        return true
    }

    function insert(index, item) {
        if (!canAdd || !Number.isInteger(index) || index < 0 || index > itemCount)
            return false
        const next = Array.isArray(model) ? model.slice() : []
        if (item === undefined)
            item = typeof createItem === "function" ? createItem(index) : ""
        if (item === undefined)
            return false
        next.splice(index, 0, item)
        publish(next)
        keys.insert(index, {uid: ++state.sequence})
        added(item, index)
        return true
    }

    implicitWidth: 400
    implicitHeight: body.implicitHeight

    Component.onCompleted: {
        state.ready = true
        state.reset()
    }
    onModelChanged: if (state.ready && !state.internalChange)
        state.reset()

    ListModel {
        id: keys
    }
    QtObject {
        id: state

        property int sequence: 0
        property bool ready: false
        property bool internalChange: false

        function reset() {
            keys.clear()
            for (let i = 0; i < control.itemCount; ++i)
                keys.append({uid: ++sequence})
        }
    }
    Component {
        id: defaultEditor

        EInput {
            text: itemData === null || itemData === undefined ? "" : String(itemData)

            onTextEdited: control.update(itemIndex, text)
        }
    }
    Column {
        id: body

        spacing: 8
        width: control.width

        Repeater {
            id: repeater

            model: keys
            delegate: Item {
                id: row

                readonly property int rowIndex: index
                readonly property alias editor: loader.item

                function setItem(value) {
                    loader.itemData = value
                    loader.active = true
                }

                width: body.width
                implicitHeight: Math.max(actions.implicitHeight, loader.implicitHeight)

                Loader {
                    id: loader

                    property var itemData

                    readonly property int itemIndex: row.rowIndex

                    active: false
                    sourceComponent: control.itemDelegate
                    width: Math.max(0, row.width - actions.width - 6)
                }
                EButtonGroup {
                    id: actions

                    anchors.right: parent.right

                    EButton {
                        text: "↑"
                        visible: control.movable
                        enabled: row.rowIndex > 0

                        onClicked: control.move(row.rowIndex, row.rowIndex - 1)
                    }
                    EButton {
                        text: "↓"
                        visible: control.movable
                        enabled: row.rowIndex + 1 < control.itemCount

                        onClicked: control.move(row.rowIndex, row.rowIndex + 1)
                    }
                    EButton {
                        text: "−"
                        enabled: control.canRemove
                        visible: control.removable

                        onClicked: control.remove(row.rowIndex)
                    }
                }
            }

            onItemAdded: function(index, item) {
                item.setItem(control.model[index])
            }
        }
        EButton {
            plain: true
            text: control.addText
            enabled: control.canAdd
            visible: control.addable
            styleType: EStyle.Primary

            onClicked: control.add()
        }
    }
}
