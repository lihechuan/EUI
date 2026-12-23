import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

ListView {
    id: control

    property var messages: []
    property string ownRole: "user"
    property Component messageDelegate: null

    signal historyRequested()
    signal messageClicked(int index, var message)

    function messageAt(row) {
        return Array.isArray(messages) && messages[row] && typeof messages[row] === "object"
            ? messages[row] : {text: String(messages && messages[row] || "")}
    }

    function grouped(row) {
        if (row <= 0 || !Array.isArray(messages) || row >= messages.length)
            return false
        const first = messageAt(row - 1)
        const second = messageAt(row)
        return first.role === second.role && first.sender === second.sender
    }

    function append(message) {
        if (!message || typeof message !== "object")
            return false
        const follow = !count || atYEnd
        messages = (Array.isArray(messages) ? messages : []).concat([message])
        if (follow)
            Qt.callLater(positionViewAtEnd)
        return true
    }

    function prepend(older) {
        if (!Array.isArray(older) || !older.length)
            return false
        forceLayout()
        let first = indexAt(1, contentY + 1)
        if (first < 0)
            first = indexAt(1, contentY + spacing + 1)
        const anchor = first >= 0 ? itemAtIndex(first) : null
        const offset = anchor ? contentY - anchor.y : 0
        messages = older.concat(Array.isArray(messages) ? messages : [])
        forceLayout()
        if (first >= 0) {
            positionViewAtIndex(first + older.length, ListView.Beginning)
            const restored = itemAtIndex(first + older.length)
            if (restored)
                contentY = restored.y + offset
        }
        return true
    }

    clip: true
    spacing: 4
    implicitWidth: 440
    implicitHeight: 300
    ScrollBar.vertical: ScrollBar {}
    boundsBehavior: Flickable.StopAtBounds
    model: Array.isArray(messages) ? messages.length : 0
    delegate: Loader {
        id: cell

        property int row: index
        property bool grouped: control.grouped(row)
        property var message: control.messageAt(row)
        property bool outgoing: message.role === control.ownRole

        width: control.width
        sourceComponent: control.messageDelegate || bubble
    }

    onMovementEnded: if (atYBeginning)
        historyRequested()

    Component {
        id: bubble

        Column {
            id: entry

            spacing: 4
            topPadding: grouped ? 0 : 8

            EText {
                font.pixelSize: 12
                elide: Text.ElideRight
                textFormat: Text.PlainText
                visible: !grouped && text.length > 0
                x: outgoing ? entry.width - width - 12 : 4
                text: String(message.sender || message.role || "")
                width: Math.min(implicitWidth, Math.max(0, entry.width - 18))
                color: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
            }
            Rectangle {
                radius: 10
                height: label.height + 16
                x: outgoing ? entry.width - width - 12 : 4
                width: Math.min(label.implicitWidth + 24, Math.max(0, entry.width * 0.83))
                color: outgoing ? EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                    : ETheme.dark ? "#30343b" : "#edf1f7"

                EText {
                    id: label

                    wrapMode: Text.Wrap
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: String(message.text || "")
                    width: Math.max(0, parent.width - 24)
                    color: outgoing ? "white" : EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
                }
                MouseArea {
                    anchors.fill: parent

                    onClicked: control.messageClicked(row, message)
                }
            }
            EText {
                font.pixelSize: 11
                visible: text.length > 0
                textFormat: Text.PlainText
                x: outgoing ? entry.width - width - 12 : 4
                color: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
                text: [message.time, message.status].filter(Boolean).join(" · ")
            }
        }
    }
}
