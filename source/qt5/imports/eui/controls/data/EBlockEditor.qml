import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property var blocks: []
    property int currentIndex: -1
    property bool readOnly: false
    property Component blockDelegate: null

    readonly property var types: ["paragraph", "heading", "code", "image"]
    readonly property var typeLabels: [ELocale.texts.BlockParagraph, ELocale.texts.BlockHeading,
        ELocale.texts.BlockCode, ELocale.texts.Image]

    signal edited(var blocks)

    function serialize() {
        return JSON.stringify(blocks)
    }

    function publish(next, index) {
        blocks = next
        currentIndex = index
        edited(next)
        return true
    }

    function validIndex(index) {
        return Array.isArray(blocks) && Number.isInteger(index) && index >= 0 && index < blocks.length
    }

    function remove(index) {
        if (!enabled || readOnly || !validIndex(index))
            return false
        const next = blocks.slice()
        next.splice(index, 1)
        return publish(next, Math.min(index, next.length - 1))
    }

    function validBlock(block) {
        return block && types.indexOf(block.type) >= 0 && typeof block.text === "string"
            && (block.type !== "image" || !block.text || /^(file:|qrc:|data:image\/)/i.test(block.text))
    }

    function update(index, block) {
        if (!enabled || readOnly || !validIndex(index) || !validBlock(block))
            return false
        const next = blocks.slice()
        next[index] = Object.assign({}, block)
        return publish(next, index)
    }

    function move(from, to) {
        if (!enabled || readOnly || !validIndex(from) || !validIndex(to) || from === to)
            return false
        const next = blocks.slice()
        next.splice(to, 0, next.splice(from, 1)[0])
        return publish(next, to)
    }

    function insert(index, block) {
        if (!enabled || readOnly || !validBlock(block) || !Array.isArray(blocks) || !Number.isInteger(index)
            || index < 0 || index > blocks.length)
            return false
        const next = blocks.slice()
        next.splice(index, 0, Object.assign({}, block))
        return publish(next, index)
    }

    function load(input) {
        let next
        try {
            next = typeof input === "string" ? JSON.parse(input) : input
        } catch (err) {
            return false
        }
        if (!Array.isArray(next) || !next.every(function(block) { return control.validBlock(block) }))
            return false
        blocks = next.slice()
        currentIndex = next.length ? 0 : -1
        return true
    }

    implicitWidth: 580
    implicitHeight: 280

    Flow {
        id: toolbar

        spacing: 5
        width: parent.width
        visible: !control.readOnly

        Repeater {
            model: control.typeLabels

            EButton {
                size: EStyle.Small
                text: "+ " + modelData

                onClicked: {
                    if (control.insert(control.blocks.length, {type: control.types[index], text: ""}))
                        Qt.callLater(list.positionViewAtEnd)
                }
            }
        }
    }
    ListView {
        id: list

        clip: true
        spacing: 8
        width: parent.width
        ScrollBar.vertical: ScrollBar {}
        currentIndex: control.currentIndex
        height: Math.max(0, parent.height - y)
        y: toolbar.visible ? toolbar.height + 8 : 0
        model: Array.isArray(control.blocks) ? control.blocks.length : 0
        delegate: Row {
            id: line

            readonly property int row: index
            readonly property var block: control.blocks[index] || ({})

            spacing: 6
            width: list.width - 10

            Loader {
                property var block: line.block
                property int blockIndex: line.row

                sourceComponent: control.blockDelegate || standard
                width: Math.max(0, line.width - (buttons.visible ? buttons.width + 6 : 0))
            }
            EButtonGroup {
                id: buttons

                size: EStyle.Small
                visible: !control.readOnly

                EButton {
                    text: "↑"
                    enabled: line.row > 0

                    onClicked: control.move(line.row, line.row - 1)
                }
                EButton {
                    text: "↓"
                    enabled: line.row < list.count - 1

                    onClicked: control.move(line.row, line.row + 1)
                }
                EButton {
                    text: "×"

                    onClicked: control.remove(line.row)
                }
            }
        }
    }
    Component {
        id: standard

        Column {
            spacing: 6

            ETextArea {
                id: content

                width: parent.width
                readOnly: control.readOnly
                text: String(block.text || "")
                textFormat: TextEdit.PlainText
                font.bold: block.type === "heading"
                font.pixelSize: block.type === "heading" ? 22 : 14
                visible: !control.readOnly || block.type !== "image"
                placeholderText: control.typeLabels[control.types.indexOf(block.type)] || ""
                font.family: block.type === "code" ? EDefaultConfig.secondaryFontFamily : Qt.application.font.family
                validationState: block.type === "image" && text && !control.validBlock({type: "image", text: text})
                    ? EValidationState.Error : EValidationState.None

                onActiveFocusChanged: if (activeFocus)
                    control.currentIndex = blockIndex
                onTextChanged: if (activeFocus && block && block.text !== text)
                    control.update(blockIndex, Object.assign({}, block, {text: text}))
            }
            Image {
                asynchronous: true
                width: parent.width
                height: visible ? 150 : 0
                fillMode: Image.PreserveAspectFit
                source: visible ? block.text : ""
                visible: block.type === "image" && !!block.text && control.validBlock(block)
            }
        }
    }
}
