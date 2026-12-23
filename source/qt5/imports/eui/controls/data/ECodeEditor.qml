import EUI 1.0
import EUI.Private 1.0 as Private
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property var diagnostics: []
    property bool highlight: true
    property bool showToolbar: true
    property alias text: editor.text
    property alias query: search.text
    property bool caseSensitive: false
    property alias readOnly: editor.readOnly
    property alias replacement: replace.text

    readonly property alias editor: editor
    readonly property int lineCount: editor.lineCount
    readonly property int line: text.slice(0, editor.cursorPosition).split("\n").length
    readonly property int column: editor.cursorPosition - text.lastIndexOf("\n", editor.cursorPosition - 1)
    readonly property var syntaxColors: highlight ? ({
        type: ETheme.dark ? "#71ced1" : "#087f8c",
        property: ETheme.dark ? "#89b4fa" : "#315eb5",
        number: ETheme.dark ? "#e6b673" : "#a15c21",
        keyword: ETheme.dark ? "#c4a7e7" : "#8255ad",
        string: ETheme.dark ? "#a6d3a0" : "#27775b",
        comment: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
    }) : ({})

    signal diagnosticActivated(var diagnostic)

    function expression() {
        return new RegExp(query.replace(/[.*+?^$.()|[\]\\]/g, "\\$&"), caseSensitive ? "g" : "gi")
    }

    function diagnosticAt(lineNumber) {
        return Array.isArray(diagnostics) ? diagnostics.find(function(d) {
            return d && d.line === lineNumber
        }) || null : null
    }

    function findNext() {
        if (!query.length)
            return false
        const re = expression()
        re.lastIndex = editor.selectionEnd
        const match = re.exec(text) || re.exec(text)
        if (!match)
            return false
        editor.select(match.index, match.index + match[0].length)
        return true
    }

    function replaceAll() {
        if (!enabled || readOnly || !query.length)
            return 0
        let count = 0
        const next = text.replace(expression(), function() {
            count++
            return control.replacement
        })
        if (count) {
            editor.selectAll()
            editor.remove(0, editor.length)
            editor.insert(0, next)
        }
        return count
    }

    function goTo(row, col) {
        if (!Number.isInteger(row) || row < 1 || row > lineCount || !Number.isInteger(col) || col < 1)
            return false
        const lines = text.split("\n")
        const offset = lines.slice(0, row - 1).reduce(function(n, s) { return n + s.length + 1 }, 0)
        editor.cursorPosition = offset + Math.min(lines[row - 1].length, col - 1)
        editor.forceActiveFocus()
        return true
    }

    padding: 8
    font.pixelSize: 14
    implicitWidth: 580
    implicitHeight: 260
    font.family: EDefaultConfig.secondaryFontFamily
    background: ERectangle {
        radius: 6
        border.width: 1
    }
    contentItem: Item {
        Row {
            id: toolbar

            spacing: 6
            width: parent.width
            visible: control.showToolbar

            EInput {
                id: search

                clearable: true
                size: EStyle.Small
                placeholderText: ELocale.texts.TableFind
                width: Math.max(0, (toolbar.width - actions.width - 12) / 2)

                onAccepted: control.findNext()
            }
            EInput {
                id: replace

                size: EStyle.Small
                width: search.width
                enabled: !control.readOnly
                placeholderText: ELocale.texts.TableReplace
            }
            EButtonGroup {
                id: actions

                size: EStyle.Small

                EButton {
                    enabled: !!control.query
                    text: ELocale.texts.TableFindNext

                    onClicked: control.findNext()
                }
                EButton {
                    text: ELocale.texts.TableReplaceAll
                    enabled: !!control.query && !control.readOnly

                    onClicked: control.replaceAll()
                }
            }
        }
        Item {
            id: gutter

            readonly property int first: Math.max(0, Math.floor(scroll.contentY / Math.max(1, lineMetrics.height)) - 1)

            clip: true
            y: scroll.y
            height: scroll.height
            width: 32 + String(control.lineCount).length * 10

            Repeater {
                model: Math.max(0, Math.min(control.lineCount - gutter.first,
                    Math.ceil(gutter.height / Math.max(1, lineMetrics.height)) + 3))

                EText {
                    id: lineLabel

                    readonly property int number: index + gutter.first + 1
                    readonly property var issue: control.diagnosticAt(number)
                    readonly property int position: control.text.split("\n").slice(0, number - 1)
                            .reduce(function(n, s) { return n + s.length + 1 }, 0)

                    font: editor.font
                    width: gutter.width - 8
                    text: (issue ? "● " : "") + number
                    horizontalAlignment: Text.AlignRight
                    y: editor.positionToRectangle(Math.min(position, editor.length)).y - scroll.contentY
                    color: issue ? EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Danger)
                        : EPaletteManager.ThemePalette.textSecondary(ETheme.dark)

                    MouseArea {
                        hoverEnabled: true
                        anchors.fill: parent
                        ToolTip.visible: containsMouse && !!lineLabel.issue
                        ToolTip.text: String(lineLabel.issue && lineLabel.issue.message || "")

                        onClicked: {
                            control.goTo(lineLabel.number, lineLabel.issue && lineLabel.issue.column || 1)
                            if (lineLabel.issue)
                                control.diagnosticActivated(lineLabel.issue)
                        }
                    }
                }
            }
        }
        Flickable {
            id: scroll

            clip: true
            x: gutter.width
            ScrollBar.vertical: ScrollBar {}
            ScrollBar.horizontal: ScrollBar {}
            width: Math.max(0, parent.width - x)
            boundsBehavior: Flickable.StopAtBounds
            height: Math.max(0, parent.height - y)
            y: toolbar.visible ? toolbar.height + 8 : 0
            contentWidth: Math.max(width, editor.contentWidth + 14)
            contentHeight: Math.max(height, editor.contentHeight + 10)

            TextEdit {
                id: editor

                font: control.font
                selectByMouse: true
                activeFocusOnTab: true
                persistentSelection: true
                wrapMode: TextEdit.NoWrap
                textFormat: TextEdit.PlainText
                width: Math.max(scroll.width, contentWidth)
                height: Math.max(scroll.height, contentHeight)
                color: EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
                selectionColor: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)

                Keys.onPressed: function(event) {
                    if (control.showToolbar && event.matches(StandardKey.Find)) {
                        search.forceActiveFocus()
                        search.selectAll()
                        event.accepted = true
                    }
                }
                onCursorRectangleChanged: {
                    if (cursorRectangle.y < scroll.contentY)
                        scroll.contentY = cursorRectangle.y
                    else if (cursorRectangle.y + cursorRectangle.height > scroll.contentY + scroll.height)
                        scroll.contentY = cursorRectangle.y + cursorRectangle.height - scroll.height
                    if (cursorRectangle.x < scroll.contentX)
                        scroll.contentX = cursorRectangle.x
                    else if (cursorRectangle.x + 4 > scroll.contentX + scroll.width)
                        scroll.contentX = cursorRectangle.x + 4 - scroll.width
                }
            }
        }
    }

    onSyntaxColorsChanged: if (document && document.document)
        document.setSyntaxColors(syntaxColors)

    FontMetrics {
        id: lineMetrics

        font: editor.font
    }
    Private.TextDocument {
        id: document

        document: editor.textDocument

        Component.onCompleted: setSyntaxColors(control.syntaxColors)
    }
}
