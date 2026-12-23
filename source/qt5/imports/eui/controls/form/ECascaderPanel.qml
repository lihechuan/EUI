import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property alias lazy: selector.lazy
    property alias query: selector.query
    property alias value: selector.value
    property alias options: selector.options
    property alias emitPath: selector.emitPath
    property alias lazyLoad: selector.lazyLoad
    property alias multiple: selector.multiple
    property alias labelRole: selector.labelRole
    property alias valueRole: selector.valueRole
    property alias filterable: selector.filterable
    property alias childrenRole: selector.childrenRole
    property alias filterMethod: selector.filterMethod
    property alias nodeDelegate: selector.nodeDelegate
    property alias checkStrictly: selector.checkStrictly
    property alias expandTrigger: selector.expandTrigger

    readonly property alias nodePaths: selector.nodePaths
    readonly property alias selectedLabel: selector.selectedLabel

    signal selected(var value)
    signal loadFailed(string message)

    function clearSelection() {
        selector.clearSelection()
    }

    function commitPath(path) {
        return selector.commitPath(path)
    }

    function checkedState(path) {
        return selector.checkedState(path)
    }

    function checkPath(path, checked) {
        return selector.checkPath(path, checked)
    }

    function selectLevel(level, index) {
        return selector.selectLevel(level, index)
    }

    padding: 6
    implicitWidth: 420
    contentItem: Item {
        id: body

        clip: true
    }
    background: ERectangle {
        radius: 6
        border.width: 1
    }
    implicitHeight: Math.max(48, selector.popup.contentItem.implicitHeight + 2 * padding)

    Component.onCompleted: {
        selector.preparePanel()
        const panel = selector.popup.contentItem
        panel.parent = body
        panel.anchors.fill = body
    }

    ECascader {
        id: selector

        visible: false
        width: control.availableWidth

        onEffectiveOptionsChanged: preparePanel()
        onSelected: function(value) { control.selected(value) }
        onLoadFailed: function(message) { control.loadFailed(message) }
    }
}
