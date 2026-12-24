import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property var options: []
    property string title: ""
    property var value: false
    property string description: ""
    property string editorType: "switch"
    property Component editorDelegate: null

    readonly property alias editor: field.item

    signal edited(var value)

    function commit(next) {
        if (!enabled || next === value || next === undefined)
            return false
        EValueUtils.setControlValue(control, next)
        edited(next)
        return true
    }

    padding: 14
    implicitWidth: 420
    background: ERectangle {
        radius: 8
        border.width: 1
    }
    implicitHeight: Math.max(labels.implicitHeight, field.implicitHeight) + 2 * padding
    contentItem: Item {
        Column {
            id: labels

            spacing: 4
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - field.width - 12)

            EText {
                font.bold: true
                text: control.title
                width: parent.width
                wrapMode: Text.Wrap
                textFormat: Text.PlainText
            }
            EText {
                font.pixelSize: 12
                width: parent.width
                wrapMode: Text.Wrap
                visible: text.length > 0
                text: control.description
                textFormat: Text.PlainText
                color: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
            }
        }
        Loader {
            id: field

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: control.editorDelegate || (control.editorType === "select" ? selectEditor
                : control.editorType === "shortcut" ? shortcutEditor : toggleEditor)
        }
    }

    Component {
        id: toggleEditor

        ESwitch {
            checked: !!control.value
            accessibleName: control.title

            onToggled: control.commit(checked)
        }
    }
    Component {
        id: shortcutEditor

        EShortcutPicker {
            sequence: String(control.value || "")
            width: Math.min(180, control.availableWidth * 0.5)

            onCaptured: function(sequence) { control.commit(sequence) }
        }
    }
    Component {
        id: selectEditor

        ESelect {
            value: control.value
            model: control.options
            width: Math.min(180, control.availableWidth * 0.5)
            textRole: model && model[0] && model[0].label !== undefined ? "label" : ""
            valueRole: model && model[0] && model[0].value !== undefined ? "value" : ""

            onChanged: function(value) { control.commit(value) }
        }
    }
}
