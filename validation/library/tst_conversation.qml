import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_historyTheme() {
        const history = createTemporaryObject(undo, root)
        const dark = ETheme.dark
        try {
            history.push("edit", 12)
            tryVerify(function() { return !!history.itemAtIndex(0) })
            const label = history.itemAtIndex(0).contentItem
            for (const mode of [true, false]) {
                ETheme.setDark(mode)
                compare(label.color, EPaletteManager.ThemePalette.textPrimary(mode))
            }
        } finally {
            ETheme.setDark(dark)
        }
    }

    function test_history() {
        const history = createTemporaryObject(undo, root)
        history.reset(10)
        verify(!history.undo())
        verify(history.push("edit", 12))
        verify(history.push("move", 14))
        verify(history.undo())
        compare(history.currentValue, 12)
        verify(history.redo())
        verify(history.goTo(0))
        verify(history.push("rename", 24))
        verify(!history.redo())
        history.limit = 1
        verify(history.push("delete", 32))
        verify(history.undo())
        compare(history.currentValue, 24)
        verify(!history.goTo(-1))
    }

    function test_submit() {
        const box = createTemporaryObject(draft, root)
        verify(!box.send())
        verify(box.attach("a.txt"))
        verify(!box.removeAttachment(1))
        verify(box.removeAttachment(0))
        box.text = "one"
        box.busy = true
        verify(!box.send())
        box.busy = false
        box.input.forceActiveFocus()
        box.input.cursorPosition = box.text.length
        keyClick(Qt.Key_Return, Qt.ShiftModifier)
        verify(box.text.length > 3)
        keyClick(Qt.Key_Return)
        compare(box.text, "")
        verify(box.attach({name: "two.txt"}))
        verify(box.send())
        compare(box.attachments.length, 0)
    }

    function test_threads() {
        const card = createTemporaryObject(comment, root)
        card.replies = [{author: "a", replies: [{author: "b"}]}, {author: "c"}]
        compare(card.comments.length, 4)
        compare(card.comments[2].path.join("/"), "0/0")
        compare(card.comments[3].comment.author, "c")
        const md = createTemporaryObject(reader, root)
        md.text = "# Title\n~~~cpp\nint x = 1"
        compare(md.blocks.length, 2)
        compare(md.blocks[1].language, "cpp")
        md.append("\n~~~~\n[link](https://example.org/)")
        compare(md.blocks.length, 3)
        compare(md.blocks[1].text, "int x = 1")
        verify(!md.blocks[2].code)
    }

    function test_messages() {
        const chat = createTemporaryObject(conversation, root, {height: 170})
        const rows = []
        for (let i = 0; i < 32; i++)
            rows.push({text: "line " + i, sender: i % 3 ? "guest" : "other", role: "guest"})
        chat.messages = rows
        verify(chat.grouped(2))
        verify(!chat.grouped(3))
        chat.forceLayout()
        chat.positionViewAtIndex(13, ListView.Beginning)
        chat.contentY += 7
        const index = chat.indexAt(4, chat.contentY + 1)
        verify(index > 0)
        const before = chat.itemAtIndex(index).y - chat.contentY
        verify(!chat.prepend([]))
        verify(chat.prepend([{text: "older"}, {text: "next"}]))
        wait(25)
        compare(chat.indexAt(4, chat.contentY + 1), index + 2)
        compare(Math.round(chat.itemAtIndex(index + 2).y - chat.contentY), Math.round(before))
        verify(chat.append({role: "user", text: "ok"}))
        compare(chat.count, 35)
    }

    function test_desktop() {
        const bar = createTemporaryObject(status, root, {text: "saved"})
        verify(!bar.showMessage("bad", -1))
        verify(bar.showMessage("loading", 20))
        compare(bar.displayText, "loading")
        tryCompare(bar, "displayText", "saved", 500)
        const nav = createTemporaryObject(bottom, root, {items: [{label: "one"}, {label: "two", disabled: true}, "last"]})
        verify(!nav.select(1))
        verify(nav.step(1))
        compare(nav.currentIndex, 2)
        verify(nav.step(1))
        compare(nav.currentIndex, 0)
        const card = createTemporaryObject(setting, root)
        verify(card.commit(true))
        compare(card.editor.checked, true)
        card.editorType = "shortcut"
        verify(card.commit("Ctrl+P"))
        compare(card.editor.sequence, "Ctrl+P")
        card.options = ["a", "b"]
        card.editorType = "select"
        verify(card.commit("b"))
        compare(card.editor.value, "b")
        const popup = createTemporaryObject(trigger, root, {target: nav})
        verify(popup.show())
        tryCompare(popup, "visible", true)
        popup.hide()
        tryCompare(popup, "visible", false)
    }

    width: 800
    height: 600
    visible: true
    when: windowShown
    name: "Conversation"

    Component {
        id: conversation

        EChatView {}
    }
    Component {
        id: draft

        EChatInput {}
    }
    Component {
        id: comment

        EComment {}
    }
    Component {
        id: reader

        EMarkdown {}
    }
    Component {
        id: undo

        EUndoView {}
    }
    Component {
        id: bottom

        EBottomNavigation {}
    }
    Component {
        id: status

        EStatusBar {}
    }
    Component {
        id: setting

        ESettingCard {}
    }
    Component {
        id: trigger

        ETrigger {
            popupDelegate: EText { text: "Content" }
        }
    }
}
