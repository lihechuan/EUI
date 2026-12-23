import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

ScrollView {
    id: control

    property string text: ""
    property bool follow: false
    property bool showCopy: true

    readonly property var blocks: splitBlocks()
    readonly property alias view: control.contentItem

    signal codeCopied(string code)
    signal linkActivated(string link)

    function append(chunk) {
        text += String(chunk)
        if (follow)
            Qt.callLater(scrollToEnd)
    }

    function scrollToEnd() {
        contentItem.contentY = Math.max(0, contentHeight - availableHeight)
    }

    function splitBlocks() {
        const lines = text.replace(/\r\n?/g, "\n").split("\n")
        const result = []
        let buffer = []
        let language = ""
        let marker = ""
        function flush() {
            if (buffer.length || marker)
                result.push({code: !!marker, language: language, text: buffer.join("\n")})
            buffer = []
        }
        for (const line of lines) {
            const fence = /^ {0,3}(\x60{3,}|~{3,})(.*)$/.exec(line)
            if (!marker && fence) {
                flush()
                marker = fence[1]
                language = fence[2].trim().split(/\s+/)[0]
            } else if (marker && fence && fence[1][0] === marker[0]
                && fence[1].length >= marker.length && !fence[2].trim()) {
                flush()
                marker = ""
                language = ""
            } else {
                buffer.push(line)
            }
        }
        flush()
        return result
    }

    clip: true
    implicitWidth: 460
    implicitHeight: 280
    contentWidth: availableWidth
    contentHeight: body.implicitHeight

    Column {
        id: body

        spacing: 8
        width: control.availableWidth

        Repeater {
            model: control.blocks

            Loader {
                id: section

                property var block: modelData

                width: body.width
                sourceComponent: block.code ? sourceBlock : paragraph
            }
        }
    }
    Component {
        id: sourceBlock

        ECodeView {
            code: block.text
            language: block.language
            showCopy: control.showCopy
            implicitHeight: Math.min(360, Math.max(72, contentHeight))

            onCopied: function(text) { control.codeCopied(text) }
        }
    }
    Component {
        id: paragraph

        TextEdit {
            readOnly: true
            text: block.text
            selectByMouse: true
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.MarkdownText
            color: EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
            font.pixelSize: EDefaultConfig.controlFontPixelSize(EStyle.Medium)

            onLinkActivated: function(link) { control.linkActivated(link) }
        }
    }
}
