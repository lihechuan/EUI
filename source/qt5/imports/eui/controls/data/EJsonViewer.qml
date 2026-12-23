import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property var value: null
    property int maxDepth: 64
    property bool expanded: true
    property var toggledPaths: []
    property string filterText: ""
    property string sourceText: ""

    readonly property var nodes: flatten()
    readonly property var parsed: parseValue()
    readonly property string jsonText: parsed.text
    readonly property string parseError: parsed.error

    signal pathCopied(string path, var value)

    function copyPath(item) {
        if (!item || typeof item.path !== "string" || !tools.copyText(item.path))
            return false
        pathCopied(item.path, item.value)
        return true
    }

    function toggle(path) {
        if (!nodes.some(function(item) { return item.path === path && item.expandable }))
            return false
        toggledPaths = toggledPaths.indexOf(path) >= 0
            ? toggledPaths.filter(function(key) { return key !== path }) : toggledPaths.concat([path])
        return true
    }

    function parseValue() {
        try {
            const node = sourceText.length ? JSON.parse(sourceText) : value
            const text = JSON.stringify(node, null, 2)
            if (text === undefined)
                throw new Error("Invalid JSON")
            return {value: node, text: text, error: ""}
        } catch (error) {
            return {text: "", error: String(error)}
        }
    }

    function flatten() {
        if (parseError)
            return []
        const query = filterText.trim().toLowerCase()
        const result = []
        function visit(node, path, depth, label) {
            const object = node !== null && typeof node === "object"
            const keys = object ? Object.keys(node) : []
            const array = Array.isArray(node)
            const expandable = keys.length > 0 && depth < Math.min(control.maxDepth, 128)
            const open = expandable && (!!query || control.expanded !== (control.toggledPaths.indexOf(path) !== -1))
            const text = object ? (array ? "[" + keys.length + "]" : "{" + keys.length + "}") : JSON.stringify(node)
            const position = result.length
            result.push({path: path, label: label + ": " + text, value: node, depth: depth, expandable: expandable, open: open})
            if (open) {
                keys.forEach(function(key) {
                    const suffix = array ? "[" + key + "]" : /^[a-zA-Z_$][\w$]*$/.test(key)
                        ? "." + key : "[" + JSON.stringify(key) + "]"
                    visit(node[key], path + suffix, depth + 1, key)
                })
            }
            if (query && result.length === position + 1
                    && (label + " " + text).toLowerCase().indexOf(query) === -1)
                result.pop()
        }
        visit(parsed.value, "$", 0, "$")
        return result
    }

    padding: 8
    implicitWidth: 440
    implicitHeight: 300
    background: ERectangle {
        radius: 6
        border.width: 1
    }
    contentItem: Item {
        EInput {
            id: search

            clearable: true
            width: parent.width
            text: control.filterText
            placeholderText: ELocale.texts.JsonSearch

            onCleared: control.filterText = ""
            onTextEdited: control.filterText = text
        }
        ListView {
            id: list

            clip: true
            width: parent.width
            model: control.nodes
            y: search.height + 6
            ScrollBar.vertical: ScrollHandle {}
            height: Math.max(0, parent.height - y)
            delegate: Item {
                width: list.width - 10
                implicitHeight: Math.max(30, label.implicitHeight + 4)

                ETextButton {
                    id: branch

                    width: 24
                    minHeight: 24
                    visible: modelData.expandable
                    text: modelData.open ? "−" : "+"
                    x: Math.min(parent.width / 2, modelData.depth * 16)

                    onClicked: control.toggle(modelData.path)
                }
                EHighlight {
                    id: label

                    x: branch.x + 24
                    text: modelData.label
                    keywords: control.filterText
                    width: Math.max(0, parent.width - x - 32)
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: EDefaultConfig.secondaryFontFamily
                }
                ETextButton {
                    minHeight: 24
                    iconSource: EIcons.COPY
                    anchors.right: parent.right
                    accessibleName: ELocale.texts.CopyPath

                    onClicked: control.copyPath(modelData)
                }
            }
        }
        EText {
            type: "danger"
            width: parent.width
            y: search.height + 6
            text: control.parseError
            textFormat: Text.PlainText
            wrapMode: Text.WrapAnywhere
        }
    }

    onValueChanged: toggledPaths = []
    onExpandedChanged: toggledPaths = []
    onSourceTextChanged: toggledPaths = []

    CodeTools {
        id: tools
    }
}
