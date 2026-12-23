import EUI 1.0
import QtQuick 2.15

EOverflowList {
    id: control

    property bool closable: false
    property int styleType: EStyle.Primary

    signal removed(int index, var item)

    function remove(index) {
        if (!enabled || !Array.isArray(items) || !Number.isInteger(index) || index < 0 || index >= items.length)
            return false
        const next = items.slice()
        const item = next.splice(index, 1)[0]
        items = next
        removed(index, item)
        return true
    }

    itemDelegate: ETag {
        closable: control.closable
        text: control.label(itemData)
        styleType: itemData && itemData.styleType !== undefined ? itemData.styleType : control.styleType

        onClosed: control.remove(itemIndex)
        onClicked: control.activated(itemIndex, itemData)
    }
}
