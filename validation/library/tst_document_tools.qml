import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_fileRoot() {
        const view = createTemporaryObject(explorer, root)
        compare(view.entries.length, 0)
        verify(!view.up())
        verify(!view.open("file:///"))
        view.rootFolder = "https://example.org/"
        verify(view.errorString.length > 0)
        verify(!view.open("file:///"))
        compare(view.currentFolder.toString(), "")
    }

    function test_preview() {
        const preview = createTemporaryObject(proof, root)
        preview.html = "<h1>Page 1</h1><p style='page-break-before:always'>Page 2</p>"
        verify(preview.refresh())
        compare(preview.pageCount, 2)
        verify(!preview.goToPage(3))
        verify(preview.goToPage(2))
        verify(!preview.setZoom(NaN))
        verify(!preview.setZoom(3.5))
        verify(preview.setZoom(0.5))
        verify(preview.refresh())
        tryCompare(preview.pageImage, "status", Image.Ready)
        compare(preview.pageImage.width, 397)
        verify(!preview.printTo(""))
        verify(!preview.exportPdf("file:///"))
    }

    function test_document() {
        const doc = createTemporaryObject(editor, root)
        doc.html = "<h1>Title</h1><p>This is <b>bold</b></p>"
        doc.header = "Test"
        doc.footer = "End"
        verify(doc.preview.refresh())
        compare(doc.pageCount, 1)
        verify(!doc.openDocx("file:///missing-eui-document.docx"))
        verify(doc.editor.plainText.indexOf("Title") >= 0)
        verify(!doc.saveDocx("https://example.org/document.docx"))
        verify(!doc.saveDocx(""))
        verify(doc.openDocx(Qt.resolvedUrl("data/manual-page.docx")))
        compare(doc.editor.plainText.replace(/[\u2028\u2029]/g, "\n"), "Bold text\n你好\nSECOND PAGE")
        verify(doc.preview.refresh())
        compare(doc.pageCount, 2)
        doc.readOnly = true
        verify(!doc.saveDocx("any.docx"))
    }

    function test_documentTable() {
        const doc = createTemporaryObject(editor, root)
        verify(doc.openDocx(Qt.resolvedUrl("data/simple-grid.docx")))
        verify(!doc.partialImport)
        compare((doc.html.match(/<table\b/g) || []).length, 1)
        compare((doc.html.match(/<tr\b/g) || []).length, 2)
        compare((doc.html.match(/<td\b/g) || []).length, 4)
        for (const text of ["Before", "Plan", "价格", "Box", "X2", "29.50", "After"])
            verify(doc.editor.plainText.includes(text), text)
        verify(doc.preview.refresh())
        compare(doc.pageCount, 2)
        verify(doc.openDocx(Qt.resolvedUrl("data/irregular-grid.docx")))
        verify(doc.partialImport)
        verify(doc.editor.plainText.includes("X2"))
        verify(doc.openDocx(Qt.resolvedUrl("data/merged-grid.docx")))
        verify(!doc.partialImport)
        compare((doc.html.match(/<td\b/g) || []).length, 11)
        compare((doc.html.match(/colspan="2"/g) || []).length, 2)
        compare((doc.html.match(/rowspan="2"/g) || []).length, 2)
        for (const text of ["项目", "价格", "X1", "X2", "24", "After"])
            verify(doc.editor.plainText.includes(text), text)
        verify(doc.preview.refresh())
        compare(doc.pageCount, 2)
        doc.splitView = false
        doc.previewOnly = true
        verify(doc.preview.setZoom(1))
        verify(doc.preview.refresh())
        const page = doc.preview.pageImage
        tryCompare(page, "status", Image.Ready)
        verify(waitForItemPolished(page))
        const image = grabImage(page)
        const scale = image.width / page.width
        let longest = 0
        for (let y = Math.round(75 * scale); y < 240 * scale; ++y) {
            let run = 0
            for (let x = Math.round(50 * scale); x < 240 * scale; ++x) {
                run = image.red(x, y) < 210 ? run + 1 : 0
                longest = Math.max(longest, run)
            }
        }
        verify(longest >= 48 * scale, "Missing table border, longest line " + longest)
    }

    width: 800
    height: 600
    visible: true
    when: windowShown
    name: "DocumentTools"

    Component {
        id: proof

        EPrintPreview {}
    }
    Component {
        id: editor

        EDocumentEditor {}
    }
    Component {
        id: explorer

        EFileExplorer {}
    }
}
