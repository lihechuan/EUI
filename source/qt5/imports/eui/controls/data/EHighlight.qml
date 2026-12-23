import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property string text: ""
    property var keywords: []
    property bool caseSensitive: false
    property color highlightColor: ETheme.dark ? "#80521a" : "#ffe69a"
    property color highlightTextColor: ETheme.dark ? "#ffffff" : "#492600"

    readonly property var result: renderText()
    readonly property int matchCount: result.count
    readonly property string renderedText: result.html

    function escapeHtml(value) {
        return value.replace(/&/g, "&amp;").replace(/</g, "&lt;")
                .replace(/>/g, "&gt;").replace(/\n/g, "<br>")
    }

    function renderText() {
        const words = (Array.isArray(keywords) ? keywords : [keywords]).filter(function(word) {
            return typeof word === "string" && word.length
        }).sort(function(a, b) { return b.length - a.length })
        if (!words.length || !text)
            return {html: escapeHtml(text), count: 0}
        const pattern = words.map(function(word) {
            return word.replace(/[.*+?^$(){}|[\]\\]/g, "\\$&")
        }).join("|")
        const matcher = new RegExp(pattern, caseSensitive ? "g" : "gi")
        let html = ""
        let start = 0
        let count = 0
        let match = matcher.exec(text)
        while (match) {
            html += escapeHtml(text.slice(start, match.index))
                + "<span style=\"background-color:" + highlightColor + "; color:"
                + highlightTextColor + "\"><b>" + escapeHtml(match[0]) + "</b></span>"
            start = matcher.lastIndex
            count++
            match = matcher.exec(text)
        }
        return {html: html + escapeHtml(text.slice(start)), count: count}
    }

    implicitWidth: implicitContentWidth
    implicitHeight: implicitContentHeight
    font.pixelSize: EDefaultConfig.controlFontPixelSize(EStyle.Medium)
    contentItem: EText {
        font: control.font
        textFormat: Text.RichText
        text: control.renderedText
        wrapMode: Text.WrapAnywhere
    }
}
