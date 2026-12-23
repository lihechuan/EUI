import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Column {
    id: control

    property int indent: 24
    property var replies: []
    property string text: ""
    property string time: ""
    property string author: ""
    property Component actionDelegate: null
    property var actions: [ELocale.texts.ChatReply]

    readonly property var comments: flatten()

    signal actionTriggered(string action, var comment, var path)

    function flatten() {
        const result = []
        const root = {author: author, text: text, time: time, replies: replies, actions: actions}
        const stack = [{comment: root, path: [], parents: []}]
        while (stack.length) {
            const item = stack.pop()
            const entry = item.comment
            if (!entry || typeof entry !== "object" || item.parents.indexOf(entry) >= 0)
                continue
            result.push({comment: entry, path: item.path})
            if (Array.isArray(entry.replies)) {
                const parents = item.parents.concat([entry])
                for (let i = entry.replies.length - 1; i >= 0; --i)
                    stack.push({comment: entry.replies[i], path: item.path.concat(i), parents: parents})
            }
        }
        return result
    }

    width: 380
    spacing: 12

    Repeater {
        model: control.comments

        Row {
            id: line

            readonly property var path: modelData.path
            readonly property var comment: modelData.comment

            spacing: 10
            width: control.width - x
            x: Math.min(path.length * Math.max(0, control.indent), control.width * 0.32)

            EAvatar {
                size: 32
                source: line.comment.avatar || ""
                text: String(line.comment.author || "?").slice(0, 1)
            }
            Column {
                spacing: 5
                width: Math.max(0, line.width - 42)

                EText {
                    font.bold: true
                    width: parent.width
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAnywhere
                    text: String(line.comment.author || "") + (line.comment.time ? "   " + line.comment.time : "")
                }
                EText {
                    width: parent.width
                    wrapMode: Text.Wrap
                    textFormat: Text.PlainText
                    text: String(line.comment.text || "")
                }
                Flow {
                    spacing: 6
                    width: parent.width
                    visible: !custom.active

                    Repeater {
                        model: Array.isArray(line.comment.actions) ? line.comment.actions : control.actions

                        EButton {
                            size: EStyle.Small
                            text: String(modelData)

                            onClicked: control.actionTriggered(text, line.comment, line.path)
                        }
                    }
                }
                Loader {
                    id: custom

                    property var path: line.path
                    property var comment: line.comment

                    visible: active
                    active: control.actionDelegate !== null
                    sourceComponent: control.actionDelegate
                }
            }
        }
    }
}
