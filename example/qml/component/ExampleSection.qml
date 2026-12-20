import QtQuick 2.15

Item {
    id: control
    default property alias content: cardLoader.sourceComponent

    property int exampleCount: 1
    property bool activated: false
    property string componentName: ""

    readonly property alias loadedCard: cardLoader.item
    readonly property bool selected: !page || page.selectedComponent.length === 0
        || page.selectedComponent === componentName
    readonly property var page: {
        let ancestor = parent
        while (ancestor) {
            if (ancestor.examplePage === true)
                return ancestor
            ancestor = ancestor.parent
        }
        return null
    }
    readonly property bool inViewport: {
        if (!page)
            return true
        if (!page.previewsReady)
            return false
        page.contentY
        page.height
        let ancestor = control
        while (ancestor && ancestor !== page) {
            ancestor.y
            ancestor = ancestor.parent
        }
        const position = mapToItem(page, 0, 0)
        return position.y < page.height && position.y + implicitHeight > 0
    }

    visible: selected
    width: parent ? parent.width : 0
    implicitHeight: !selected ? 0 : cardLoader.item ? cardLoader.item.implicitHeight
        : Math.max(1, exampleCount) * 400

    onSelectedChanged: if (!selected)
        activated = false

    Timer {
        interval: 0
        running: control.selected && !control.activated && control.inViewport

        onTriggered: {
            const column = control.parent
            if (column && typeof column.forceLayout === "function")
                column.forceLayout()
            control.activated = control.selected && control.inViewport
        }
    }
    Loader {
        id: cardLoader

        width: parent.width
        active: control.selected && (control.activated || !control.page)

        onLoaded: {
            if (item.title !== undefined && item.title.length === 0)
                item.title = control.componentName
            finishTimer.restart()
            if (item.titleVisible !== undefined)
                item.titleVisible = Qt.binding(function() {
                    return !control.page || control.page.selectedComponent.length === 0
                })
        }
    }
    Timer {
        id: finishTimer

        interval: 0

        onTriggered: {
            const card = cardLoader.item
            if (!card)
                return
            if (card.code !== undefined && card.code.length === 0
                && !card.hasSource && typeof exampleData !== "undefined")
                card.code = exampleData.codeFor(control.componentName)
            if (control.page && typeof control.page.updateExampleCount === "function")
                control.page.updateExampleCount()
        }
    }
}
