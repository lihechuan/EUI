import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_blocks() {
        const doc = createTemporaryObject(block, root)
        verify(doc.insert(0, {type: "heading", text: "title"}))
        verify(!doc.insert(0, {type: "unexpected", text: ""}))
        verify(doc.insert(1, {type: "paragraph", text: "one"}))
        verify(doc.insert(1, {type: "code", text: "two"}))
        compare(doc.blocks.length, 3)
        const saved = doc.serialize()
        verify(doc.move(0, 2))
        compare(doc.blocks[2].text, "title")
        verify(doc.remove(2))
        verify(doc.update(0, {type: "paragraph", text: "text"}))
        verify(!doc.load("bad"))
        compare(doc.blocks.length, 2)
        verify(doc.load(saved))
        compare(doc.blocks[1].text, "two")
        doc.readOnly = true
        verify(!doc.remove(0))
        wait(30)
    }

    function test_editor() {
        const code = createTemporaryObject(editor, root, {text: "Item {\n    property string name: \"中文😀\"\n}\n"})
        compare(code.lineCount, 4)
        verify(code.goTo(2, 5))
        compare(code.line, 2)
        compare(code.column, 5)
        verify(!code.goTo(0, 1))
        code.query = "中文😀"
        verify(code.findNext())
        compare(code.editor.selectedText, code.query)
        code.replacement = "$&"
        compare(code.replaceAll(), 1)
        verify(code.text.indexOf("$&") >= 0)
        code.query = "."
        verify(!code.findNext())
        code.diagnostics = [{line: 3, message: "missing"}]
        compare(code.diagnosticAt(3).message, "missing")
        code.readOnly = true
        code.query = "Item"
        compare(code.replaceAll(), 0)
        code.highlight = false
        code.highlight = true
        wait(30)
    }

    function test_diff() {
        const diff = createTemporaryObject(viewer, root)
        verify(!diff.nextChange())
        diff.before = "A\nB\nC\nD\nE\nF\nG"
        diff.after = "A\nX\nY\nC\nE\nF\nH"
        compare(diff.rows.length, 8)
        compare(diff.changeCount, 3)
        compare(diff.rows[1].type, "changed")
        compare(diff.rows[2].type, "added")
        compare(diff.rows[4].type, "deleted")
        verify(diff.nextChange())
        compare(diff.currentChange, 0)
        verify(diff.previousChange())
        compare(diff.currentChange, 2)
        verify(!diff.goToChange(4))
        diff.before = "A\nB  \nC"
        diff.after = "A\nB\nC"
        diff.ignoreWhitespace = true
        compare(diff.changeCount, 0)
        diff.after = ""
        compare(diff.rows.length, 3)
        compare(diff.rows[0].type, "deleted")
        diff.before = "a\nb\na"
        diff.after = "a\na"
        compare(diff.rows[1].type, "deleted")
        wait(20)
    }

    width: 800
    height: 600
    visible: true
    name: "TextTools"
    when: windowShown

    Component {
        id: editor

        ECodeEditor {}
    }
    Component {
        id: viewer

        EDiffViewer {}
    }
    Component {
        id: block

        EBlockEditor {}
    }
}
