import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property var fields: []
    property var object: ({})
    property bool editable: true
    property int labelWidth: 120
    property var collapsedGroups: []

    readonly property var rows: collect()

    signal valueEdited(string name, var value)

    function valueFor(name) {
        return object && object[name] !== undefined ? object[name] : ""
    }

    function definition(name) {
        return state.schema.find(function(field) { return field.name === name })
    }

    function modified(name) {
        const field = definition(name)
        return !!field && original(field) !== valueFor(name)
    }

    function resetField(name) {
        const field = definition(name)
        return field ? setValue(name, original(field)) : false
    }

    function original(field) {
        return field.defaultValue === undefined ? state.defaults[field.name] : field.defaultValue
    }

    function toggleGroup(title) {
        collapsedGroups = collapsedGroups.indexOf(title) >= 0
            ? collapsedGroups.filter(function(t) { return t !== title }) : collapsedGroups.concat(title)
    }

    function editorFor(field) {
        if (Array.isArray(field.options))
            return options
        const type = field.type || typeof valueFor(field.name)
        return type === "boolean" || type === "bool" ? toggle : type === "color" ? colorEditor : input
    }

    function collect() {
        const groups = []
        const result = []
        state.schema.forEach(function(field) {
            const title = field.group || ""
            if (groups.indexOf(title) === -1)
                groups.push(title)
        })
        groups.forEach(function(title) {
            if (title)
                result.push({title: title})
            if (!title || control.collapsedGroups.indexOf(title) === -1)
                state.schema.forEach(function(field) {
                    if ((field.group || "") === title)
                        result.push({field: field})
                })
        })
        return result
    }

    function setValue(name, value) {
        const field = definition(name)
        if (!enabled || !editable || !object || !field || field.readOnly || value === undefined)
            return false
        const type = field.type || typeof valueFor(name)
        if (type === "number" || type === "int" || type === "real") {
            if ((typeof value !== "number" && typeof value !== "string") || !String(value).trim().length
                    || !isFinite(value) || (type === "int" && !Number.isInteger(Number(value))))
                return false
            value = Number(value)
            if (value < field.min || value > field.max)
                return false
        } else if ((type === "boolean" || type === "bool") && typeof value !== "boolean")
            return false
        if (Array.isArray(field.options) && field.options.indexOf(value) < 0)
            return false
        if (valueFor(name) === value)
            return true
        try {
            object[name] = value
        } catch (error) {
            return false
        }
        state.writing = true
        objectChanged()
        state.writing = false
        valueEdited(name, valueFor(name))
        return true
    }

    implicitWidth: 380
    implicitHeight: Math.max(38, Math.min(view.contentHeight, 340))
    contentItem: ListView {
        id: view

        clip: true
        spacing: 4
        model: control.rows
        delegate: Item {
            id: row

            readonly property var field: modelData.field
            readonly property string key: field ? field.name : ""

            height: 34
            width: view.width

            ETextButton {
                visible: !row.field
                text: (control.collapsedGroups.indexOf(modelData.title) < 0 ? "− " : "+ ") + (modelData.title || "")

                onClicked: control.toggleGroup(modelData.title)
            }
            EText {
                visible: !!row.field
                elide: Text.ElideRight
                textFormat: Text.PlainText
                width: Math.max(0, editor.x - 6)
                font.bold: control.modified(row.key)
                anchors.verticalCenter: parent.verticalCenter
                text: row.field && row.field.label || row.key
            }
            Loader {
                id: editor

                readonly property var descriptor: row.field
                readonly property string fieldName: row.key
                readonly property var fieldValue: control.valueFor(fieldName)

                anchors.verticalCenter: parent.verticalCenter
                x: Math.min(control.labelWidth, row.width * 0.45)
                enabled: control.editable && !!row.field && !row.field.readOnly
                sourceComponent: row.field ? control.editorFor(row.field) : null
                width: Math.min(Math.max(0, row.width - x - 38),
                    item && (sourceComponent === toggle || sourceComponent === colorEditor)
                        ? item.implicitWidth : Infinity)
            }
            ETextButton {
                text: "↺"
                width: 34
                anchors.right: parent.right
                accessibleName: ELocale.texts.Reset
                visible: !!row.field && editor.enabled && control.modified(row.key)

                onClicked: control.resetField(row.key)
            }
        }
    }

    onFieldsChanged: state.capture()
    Component.onCompleted: state.capture()
    onObjectChanged: if (!state.writing)
        state.capture()

    QtObject {
        id: state

        property var defaults: ({})
        property bool writing: false

        readonly property var schema: {
            const fields = Array.isArray(control.fields) && control.fields.length ? control.fields
                : Object.keys(control.object || {})
            return fields.map(function(item) {
                return typeof item === "string" ? {name: item} : item
            }).filter(function(item) {
                return item && typeof item.name === "string" && item.name.length > 0
                    && ["__proto__", "prototype", "constructor"].indexOf(item.name) < 0
            })
        }

        function capture() {
            if (!schema)
                return
            const result = Object.create(null)
            schema.forEach(function(field) { result[field.name] = control.valueFor(field.name) })
            defaults = result
        }
    }
    Component {
        id: toggle

        ESwitch {
            checked: !!fieldValue

            onClicked: control.setValue(fieldName, checked)
        }
    }
    Component {
        id: options

        ESelect {
            model: descriptor.options
            currentIndex: descriptor.options.indexOf(fieldValue)

            onActivated: function(index) {
                control.setValue(fieldName, descriptor.options[index])
            }
        }
    }
    Component {
        id: colorEditor

        EColorPicker {
            value: fieldValue

            onChanged: function(value) {
                control.setValue(fieldName, value)
            }
        }
    }
    Component {
        id: input

        EInput {
            text: String(fieldValue)

            onEditingFinished: {
                control.setValue(fieldName, text)
                text = Qt.binding(function() { return String(fieldValue) })
            }
        }
    }
}
