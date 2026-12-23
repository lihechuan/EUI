import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property var entries: []
    property string level: ""
    property bool follow: true
    property string filterText: ""
    property int historyLimit: 2000
    property bool showToolbar: true

    readonly property alias view: output
    readonly property alias pendingCount: state.pending
    readonly property var filteredEntries: filterEntries()
    readonly property var levels: ["", "debug", "info", "warning", "error"]

    signal entryAdded(var entry)

    function clear() {
        entries = []
        state.pending = 0
    }

    function resume() {
        follow = true
        output.positionViewAtEnd()
    }

    function copy() {
        return tools.copyText(filteredEntries.map(function(entry) {
            return entry.text
        }).join("\n"))
    }

    function append(text, entryLevel) {
        const entry = {text: String(text), level: String(entryLevel || "info"), timestamp: Date.now()}
        appendBatch([entry])
        entryAdded(entry)
    }

    function appendBatch(items) {
        if (!Array.isArray(items) || !items.length)
            return false
        const snapshot = Array.isArray(entries) ? entries : []
        const offset = output.contentY - output.originY
        if (!follow)
            state.pending += items.length
        entries = snapshot.concat(items).slice(-Math.max(1, historyLimit))
        if (!follow)
            output.contentY = output.originY + offset
        return true
    }

    function filterEntries() {
        const source = Array.isArray(entries) ? entries : []
        const query = filterText.trim().toLowerCase()
        const result = []
        for (let i = Math.max(0, source.length - Math.max(1, historyLimit)); i < source.length; ++i) {
            const row = source[i]
            const kind = row && row.level || "info"
            const message = String(row && row.text !== undefined ? row.text : row)
            if ((!query || message.toLowerCase().indexOf(query) >= 0) && (!level || kind === level))
                result.push({text: message, level: kind})
        }
        return result
    }

    padding: 8
    implicitWidth: 520
    implicitHeight: 280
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
                clearable: true
                size: EStyle.Small
                text: control.filterText
                placeholderText: ELocale.texts.LogSearch
                width: Math.max(0, parent.width - levelBox.width - followButton.width - actions.width - 18)

                onCleared: control.filterText = ""
                onTextEdited: control.filterText = text
            }
            ESelect {
                id: levelBox

                size: EStyle.Small
                width: Math.min(106, toolbar.width * 0.27)
                currentIndex: control.levels.indexOf(control.level)
                model: [ELocale.texts.LogAll, "Debug", ELocale.texts.Info, ELocale.texts.Warning, ELocale.texts.LogError]

                onActivated: function(index) {
                    control.level = control.levels[index]
                }
            }
            EButton {
                id: followButton

                size: EStyle.Small
                text: control.follow ? ELocale.texts.LogPause : ELocale.texts.LogFollow
                    + (state.pending ? " +" + state.pending : "")

                onClicked: control.follow = !control.follow
            }
            EButtonGroup {
                id: actions

                size: EStyle.Small

                EButton {
                    iconSource: EIcons.COPY
                    accessibleName: ELocale.texts.Copy

                    onClicked: control.copy()
                }
                EButton {
                    iconSource: EIcons.XMARK
                    accessibleName: ELocale.texts.Clear

                    onClicked: control.clear()
                }
            }
        }
        ListView {
            id: output

            clip: true
            spacing: 3
            width: parent.width
            model: control.filteredEntries
            height: Math.max(0, parent.height - y)
            y: toolbar.visible ? toolbar.height + 6 : 0
            ScrollBar.vertical: ScrollHandle {
                onPressedChanged: if (pressed)
                    control.follow = false
            }
            delegate: Row {
                spacing: 8
                width: output.width - 10

                EText {
                    width: 64
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: String(modelData.level).toUpperCase()
                    type: modelData.level === "error" ? "danger" : modelData.level === "warning" ? "warning" : "info"
                }
                EHighlight {
                    text: modelData.text
                    keywords: control.filterText.trim()
                    width: Math.max(1, parent.width - x)
                    font.family: EDefaultConfig.secondaryFontFamily
                }
            }

            onMovementStarted: control.follow = false
        }
    }

    onFilteredEntriesChanged: if (follow)
        Qt.callLater(state.scroll)
    onFollowChanged: if (follow) {
        state.pending = 0
        Qt.callLater(state.scroll)
    }

    CodeTools {
        id: tools
    }
    QtObject {
        id: state

        property int pending: 0

        function scroll() {
            if (control && control.follow)
                output.positionViewAtEnd()
        }
    }
}
