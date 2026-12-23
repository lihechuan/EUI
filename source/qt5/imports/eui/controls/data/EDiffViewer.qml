import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property string after: ""
    property string before: ""
    property bool showToolbar: true
    property bool ignoreWhitespace: false

    readonly property alias view: list
    readonly property var rows: compareLines()
    readonly property int changeCount: changes.length
    readonly property int currentChange: changes.indexOf(list.currentIndex)
    readonly property var changes: rows.reduce(function(indices, line, i) {
        if (line.type !== "equal" && (i === 0 || rows[i - 1].type === "equal"))
            indices.push(i)
        return indices
    }, [])

    signal navigated(int change, int row)

    function nextChange() {
        return goToChange((currentChange + 1) % changeCount)
    }

    function previousChange() {
        return goToChange(currentChange <= 0 ? changeCount - 1 : currentChange - 1)
    }

    function goToChange(index) {
        if (!Number.isInteger(index) || index < 0 || index >= changeCount)
            return false
        list.currentIndex = changes[index]
        list.positionViewAtIndex(list.currentIndex, ListView.Center)
        navigated(index, list.currentIndex)
        return true
    }

    function compareLines() {
        const left = before ? before.split(/\r\n?|\n/) : []
        const right = after ? after.split(/\r\n?|\n/) : []
        const result = []
        function normalize(line) {
            return ignoreWhitespace ? line.trim().replace(/\s+/g, " ") : line
        }
        const a = left.map(normalize)
        const b = right.map(normalize)
        let i = 0
        let j = 0
        function emit(type, useLeft, useRight) {
            const line = {type: type, left: useLeft ? left[i] : "", right: useRight ? right[j] : "",
                oldLine: useLeft ? i + 1 : 0, newLine: useRight ? j + 1 : 0}
            if (useLeft)
                ++i
            if (useRight)
                ++j
            result.push(line)
        }
        while (i < a.length && j < b.length && a[i] === b[j])
            emit("equal", true, true)
        let endA = a.length
        let endB = b.length
        while (endA > i && endB > j && a[endA - 1] === b[endB - 1]) {
            --endA
            --endB
        }
        const rows = endA - i
        const cols = endB - j
        const width = cols + 1
        const startA = i
        const startB = j
        const scores = rows && cols && (rows + 1) * width <= 2000000
            ? new Int32Array((rows + 1) * width) : null
        if (scores) {
            for (let r = rows - 1; r >= 0; --r) {
                for (let c = cols - 1; c >= 0; --c) {
                    const pos = r * width + c
                    scores[pos] = a[startA + r] === b[startB + c] ? scores[pos + width + 1] + 1
                        : Math.max(scores[pos + width], scores[pos + 1])
                }
            }
        }
        while (i < endA || j < endB) {
            if (i < endA && j < endB && a[i] === b[j]) {
                emit("equal", true, true)
                continue
            }
            let r = i
            let c = j
            while (r < endA && c < endB && a[r] !== b[c]) {
                const pos = (r - startA) * width + c - startB
                if (scores) {
                    if (scores[pos + width] >= scores[pos + 1])
                        ++r
                    else
                        ++c
                } else {
                    const count = Math.min(128, Math.max(endA - r, endB - c))
                    let offset = 1
                    while (offset < count && a[r + offset] !== b[c] && a[r] !== b[c + offset])
                        ++offset
                    if (offset === count) {
                        ++r
                        ++c
                    } else if (a[r + offset] === b[c]) {
                        r = Math.min(endA, r + offset)
                    } else {
                        c = Math.min(endB, c + offset)
                    }
                }
            }
            if (r === endA || c === endB) {
                r = endA
                c = endB
            }
            while (i < r && j < c)
                emit("changed", true, true)
            while (i < r)
                emit("deleted", true, false)
            while (j < c)
                emit("added", false, true)
        }
        while (i < a.length)
            emit("equal", true, true)
        return result
    }

    padding: 8
    implicitWidth: 640
    implicitHeight: 280
    background: ERectangle {
        radius: 6
        border.width: 1
    }
    contentItem: Item {
        Row {
            id: toolbar

            spacing: 6
            visible: control.showToolbar

            EButton {
                text: "↑"
                size: EStyle.Small
                enabled: !!control.changeCount
                Accessible.name: ELocale.texts.Previous

                onClicked: control.previousChange()
            }
            EButton {
                text: "↓"
                size: EStyle.Small
                enabled: !!control.changeCount
                Accessible.name: ELocale.texts.Next

                onClicked: control.nextChange()
            }
            EText {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.max(0, control.currentChange + 1) + " / " + control.changeCount
            }
        }
        ListView {
            id: list

            clip: true
            currentIndex: -1
            model: control.rows
            width: parent.width
            ScrollBar.vertical: ScrollBar {}
            height: Math.max(0, parent.height - y)
            y: toolbar.visible ? toolbar.height + 8 : 0
            delegate: Row {
                id: line

                readonly property var change: modelData
                readonly property bool active: ListView.isCurrentItem

                width: list.width
                height: Math.max(28, leftSide.implicitHeight, rightSide.implicitHeight)

                Component {
                    id: side

                    Rectangle {
                        border.width: line.active ? 1 : 0
                        implicitHeight: content.implicitHeight + 8
                        border.color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                        color: line.change.type === "equal" ? "transparent"
                            : old ? (ETheme.dark ? "#4b3034" : "#ffe8e8") : (ETheme.dark ? "#183e32" : "#e5f7ec")

                        EText {
                            id: content

                            x: 8
                            y: 4
                            textFormat: Text.PlainText
                            wrapMode: Text.WrapAnywhere
                            width: Math.max(0, parent.width - 16)
                            font.family: EDefaultConfig.secondaryFontFamily
                            text: (old ? line.change.oldLine || " " : line.change.newLine || " ")
                                + "   " + (old ? line.change.left : line.change.right)
                        }
                    }
                }
                Loader {
                    id: leftSide

                    property bool old: true

                    height: line.height
                    sourceComponent: side
                    width: line.width / 2
                }
                Loader {
                    id: rightSide

                    property bool old: false

                    height: line.height
                    sourceComponent: side
                    width: line.width / 2
                }
            }

            onModelChanged: currentIndex = -1
        }
    }
}
