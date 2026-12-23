import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property var items: []
    property int spacing: 6
    property int maxVisible: -1
    property bool collapseStart: false
    property Component itemDelegate: tag
    property Component overflowDelegate: null

    readonly property int visibleCount: fit()
    readonly property int hiddenCount: entries.count - visibleCount
    readonly property var hiddenItems: !Array.isArray(items) ? [] : collapseStart
        ? items.slice(0, hiddenCount) : items.slice(visibleCount)

    signal moreClicked(var hiddenItems)
    signal activated(int index, var item)

    function label(item) {
        return item && item.label !== undefined ? String(item.label) : String(item)
    }

    function fit() {
        const total = entries.count
        const max = maxVisible < 0 ? total : Math.min(total, maxVisible)
        let combined = 0
        let best = 0
        for (let i = 0; i < max; ++i) {
            const child = entries.itemAt(collapseStart ? total - i - 1 : i)
            if (!child)
                break
            combined += child.implicitWidth + (i ? spacing : 0)
            if (combined > width)
                break
            const extra = overflowDelegate ? custom.implicitWidth : metrics.advanceWidth("+" + (total - i - 1)) + 20
            if (i + 1 === total || combined + spacing + extra <= width)
                best = i + 1
        }
        return best
    }

    clip: true
    implicitWidth: 320
    implicitHeight: Math.max(24, line.implicitHeight)

    FontMetrics {
        id: metrics

        font: more.font
    }
    Row {
        id: line

        spacing: control.spacing
        x: control.collapseStart && control.hiddenCount ? counter.width + spacing : 0

        Repeater {
            id: entries

            model: Array.isArray(control.items) ? control.items : []
            delegate: Loader {
                readonly property int itemIndex: index
                readonly property var itemData: modelData

                sourceComponent: control.itemDelegate
                visible: control.collapseStart ? index >= control.hiddenCount : index < control.visibleCount
            }
        }
    }
    Item {
        id: counter

        visible: control.hiddenCount > 0
        x: control.collapseStart || !control.visibleCount ? 0 : line.width + control.spacing
        implicitHeight: control.overflowDelegate ? custom.implicitHeight : more.implicitHeight
        implicitWidth: control.overflowDelegate ? custom.implicitWidth : metrics.advanceWidth(more.text) + 20

        EButton {
            id: more

            size: EStyle.Small
            width: parent.width
            ToolTip.visible: hovered
            text: "+" + control.hiddenCount
            visible: !control.overflowDelegate
            ToolTip.text: control.hiddenItems.map(control.label).join(", ")

            onClicked: control.moreClicked(control.hiddenItems)
        }
        Loader {
            id: custom

            readonly property var overflowItems: control.hiddenItems

            sourceComponent: control.overflowDelegate
        }
    }
    Component {
        id: tag

        ETag {
            text: control.label(itemData)

            onClicked: control.activated(itemIndex, itemData)
        }
    }
}
