import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_tray() {
        const icon = createTemporaryObject(tray, root)
        verify(!icon.shown)
        verify(!icon.showMessage("T", "M", 100))
        icon.actions = [{id: 1, label: "one"}, {id: 2, label: "two", disabled: true}]
        verify(icon.invoke(0))
        verify(!icon.invoke(1))
        verify(!icon.invoke(2))
    }

    function test_pdf() {
        const pdf = createTemporaryObject(pdfView, root)
        verify(!pdf.ready)
        verify(!pdf.goToPage(0))
        verify(!pdf.setZoom(0))
        verify(pdf.setZoom(1.25))
        pdf.source = "https://example.org/document.pdf"
        verify(!pdf.valid)
        verify(!pdf.find("a"))
        verify(pdf.viewer === null)
    }

    function test_ribbon() {
        const view = createTemporaryObject(ribbon, root)
        view.quickActions = [{id: "save", label: "Save"}]
        view.pages = [{label: "Home", groups: [{label: "Text", actions: [{id: "b", label: "Bold"}]}]},
            {label: "Image", context: "picture"}]
        compare(view.visiblePages.length, 1)
        verify(!view.select(1))
        view.context = "picture"
        verify(view.select(1))
        compare(view.currentPage.label, "Image")
        view.context = ""
        compare(view.currentIndex, 0)
        verify(!view.invoke({id: 0, disabled: true}))
        verify(view.invoke(view.quickActions[0]))
    }

    function test_dock() {
        const view = createTemporaryObject(dock, root)
        view.panels = [{id: 0, title: "Files"}, {id: 1, title: "Help", area: "right"}]
        const saved = view.saveLayout()
        verify(view.dock(1, "left"))
        compare(view.inArea("left").length, 2)
        verify(!view.dock(0, "unknown"))
        verify(view.floatPanel(1, 280, 62))
        compare(view.floatingArea.count, 1)
        verify(!view.restoreLayout("[{}]"))
        verify(view.restoreLayout(saved))
        compare(view.floatingArea.count, 0)
        compare(view.inArea("right").length, 1)
        verify(view.dock(0, "bottom"))
        compare(view.areaAt(320, view.height - 2), "bottom")
    }

    function test_mdi() {
        const area = createTemporaryObject(mdi, root)
        verify(area.add({id: 1, title: "One"}))
        verify(!area.add({id: 1}))
        verify(area.add({id: 2, title: "Two"}))
        verify(area.arrange("tile"))
        compare(area.geometry(0).width, area.width / 2)
        verify(!area.arrange("other"))
        verify(area.setGeometry(1, Qt.rect(-10, 1000, 240, 100)))
        compare(area.geometry(0).x, 0)
        compare(area.geometry(0).y, area.height - 100)
        verify(area.arrange("cascade"))
        wait(20)
        mousePress(area, 10, 10)
        mouseMove(area, 60, 30)
        mouseRelease(area, 60, 30)
        compare(area.activeId, 1)
        compare(area.geometry(0).x, 50)
        verify(area.close(1))
        compare(area.activeId, 2)
        compare(area.count, 1)
    }

    width: 800
    height: 600
    visible: true
    name: "Workspace"
    when: windowShown

    Component {
        id: mdi

        EMdiArea {}
    }
    Component {
        id: dock

        EDockManager {}
    }
    Component {
        id: ribbon

        ERibbon {}
    }
    Component {
        id: tray

        ESystemTrayIcon {}
    }
    Component {
        id: pdfView

        EPdfViewer {}
    }
}
