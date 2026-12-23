import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

ListView {
    id: control

    property int limit: 100
    property var commands: []
    property string initialText: ELocale.texts.UndoInitial

    readonly property int position: state.step
    readonly property bool canUndo: position > 0
    readonly property bool canRedo: position < commands.length
    readonly property var currentValue: position > 0 ? commands[position - 1].value : state.original

    signal restored(int step, var value)

    function redo() {
        return goTo(position + 1)
    }

    function undo() {
        return goTo(position - 1)
    }

    function reset(value) {
        state.step = 0
        state.original = value
        commands = []
    }

    function goTo(step) {
        if (!enabled || !Number.isInteger(step) || step < 0 || step > commands.length || step === position)
            return false
        state.step = step
        restored(step, currentValue)
        return true
    }

    function push(name, value) {
        if (!enabled || typeof name !== "string" || !name.trim())
            return false
        const next = commands.slice(0, position)
        next.push({name: name, value: value})
        const drop = next.length - Math.max(1, limit)
        if (drop > 0)
            state.original = next.splice(0, drop)[drop - 1].value
        commands = next
        state.step = next.length
        return true
    }

    clip: true
    implicitWidth: 220
    implicitHeight: 200
    currentIndex: position
    model: commands.length + 1
    ScrollBar.vertical: ScrollBar {}
    delegate: ItemDelegate {
        width: control.width
        highlighted: index === control.position
        opacity: index > control.position ? 0.55 : 1
        text: index === 0 ? control.initialText : String(control.commands[index - 1].name)
        background: Rectangle {
            radius: 4
            opacity: parent.highlighted ? 0.19 : parent.hovered ? 0.1 : 0
            color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
        }
        contentItem: EText {
            text: parent.text
            elide: Text.ElideRight
            textFormat: Text.PlainText
            verticalAlignment: Text.AlignVCenter
            color: EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
        }

        onClicked: control.goTo(index)
    }

    Keys.onUpPressed: undo()
    Keys.onDownPressed: redo()
    onCommandsChanged: if (state && state.step > commands.length)
        state.step = commands.length

    QtObject {
        id: state

        property int step: 0
        property var original: null
    }
}
