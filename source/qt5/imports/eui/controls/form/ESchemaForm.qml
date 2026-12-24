import EUI 1.0
import QtQuick 2.15
import QtQml 2.15

EForm {
    id: control

    property var schema: []
    property var linkFields: null
    property Component fieldDelegate: null

    readonly property var definitions: validFields()

    signal edited(string prop, var value)

    function editorFor(key) {
        const row = getField(key)
        return row && row.field ? row.field.item : null
    }

    function resolve(value, fallback) {
        return typeof value === "function" ? value(model)
            : value === undefined ? fallback : value
    }

    function validFields() {
        const seen = []
        if (!Array.isArray(schema))
            return []
        return schema.filter(function(field) {
            if (!field || typeof field.prop !== "string" || !field.prop.trim()
                || /(^|\.)(__proto__|prototype|constructor|)(\.|$)/.test(field.prop)
                || seen.indexOf(field.prop) >= 0)
                return false
            seen.push(field.prop)
            return true
        })
    }

    function edit(prop, value) {
        if (!enabled || disabled || !model || !definitions.some(function(d) { return d.prop === prop }))
            return false
        if (!setModelValue(prop, value))
            return false
        const linked = typeof linkFields === "function" ? linkFields(prop, value, model) : null
        const next = Object.assign({}, model)
        if (linked && typeof linked === "object") {
            for (const d of definitions) {
                if (Object.prototype.hasOwnProperty.call(linked, d.prop))
                    setValueAtPath(next, d.prop, linked[d.prop])
            }
        }
        applyModelEdit(next)
        edited(prop, value)
        return true
    }

    model: ({})

    Repeater {
        model: control.definitions.length

        EFormItem {
            id: row

            readonly property var spec: control.definitions[index]
            readonly property bool showField: !!control.resolve(spec.visible, true)

            prop: spec.prop
            visible: showField
            width: control.width
            label: String(spec.label || prop)
            rules: showField ? spec.rules || [] : []
            enabled: !control.resolve(spec.disabled, false)
            required: showField && !!control.resolve(spec.required, false)

            onShowFieldChanged: if (!showField)
                clearValidate()

            Loader {
                id: input

                property var definition: row.spec
                property var modelValue: control.modelValue(row.prop)

                readonly property var choices: control.resolve(definition.options, [])

                function commit(value) {
                    return control.edit(row.prop, value)
                }

                width: parent.width
                sourceComponent: definition.delegate || (definition.type === "switch" ? toggle
                    : definition.type === "number" ? numberField
                    : definition.type === "select" ? selectField
                    : definition.type === "date" ? dateField
                    : definition.type === "custom" && control.fieldDelegate ? control.fieldDelegate
                    : textField)
            }
        }
    }
    Component {
        id: textField

        EInput {
            placeholderText: String(definition.placeholder || "")
            text: modelValue === undefined || modelValue === null ? "" : String(modelValue)

            onTextEdited: commit(text)
        }
    }
    Component {
        id: toggle

        Item {
            implicitHeight: check.implicitHeight

            ESwitch {
                id: check

                checked: !!modelValue

                onToggled: commit(checked)
            }
        }
    }
    Component {
        id: numberField

        ESpinBox {
            id: numberInput

            precision: definition.precision || 0
            from: scaledNumber(definition.min === undefined ? 0 : definition.min)
            to: scaledNumber(definition.max === undefined ? 100 : definition.max)

            onBusinessValueModified: function(value) { commit(value) }

            Binding {
                target: numberInput
                property: "numberValue"
                value: modelValue === undefined ? 0 : modelValue
            }
        }
    }
    Component {
        id: selectField

        ESelect {
            model: choices
            value: modelValue
            textRole: choices && choices[0] && choices[0].label !== undefined ? "label" : ""
            valueRole: choices && choices[0] && choices[0].value !== undefined ? "value" : ""

            onChanged: function(value) { commit(value) }
        }
    }
    Component {
        id: dateField

        EDatePicker {
            value: modelValue || ""

            onChanged: function(value) { commit(value) }
        }
    }
}
