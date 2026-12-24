import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property var rules: []
    property var fields: []
    property string conjunction: "and"

    readonly property var rows: flatten()
    readonly property var operators: ["equals", "notEqual", "contains", "greater", "less", "empty"]
    readonly property var fieldNames: Array.isArray(fields) ? fields.map(function(field) {
        return typeof field === "string" ? field : field && field.name
    }).filter(function(name) { return typeof name === "string" && name.length }) : []

    signal rulesEdited(var tree)

    function toJSON() {
        return JSON.stringify({conjunction: conjunction, rules: rules})
    }

    function removeRule(index) {
        return edit(Array.isArray(index) ? index : [index], "remove")
    }

    function addGroup(mode, parent) {
        return edit(parent || [], "append", {conjunction: mode || "and", rules: []})
    }

    function addRule(field, op, value, parent) {
        return edit(parent || [], "append", {field: field || fieldNames[0],
            operator: op || "equals", value: value === undefined ? "" : value})
    }

    function updateRule(index, key, value) {
        if (["field", "value", "operator", "conjunction"].indexOf(key) === -1)
            return false
        return edit(Array.isArray(index) ? index : [index], key, value)
    }

    function restore(tree) {
        try {
            const copy = JSON.parse(typeof tree === "string" ? tree : JSON.stringify(tree))
            if (!copy || !Array.isArray(copy.rules) || !valid(copy, 0))
                return false
            rules = copy.rules
            conjunction = copy.conjunction
            return true
        } catch (error) {
            return false
        }
    }

    function flatten() {
        const result = []
        function walk(node, path) {
            if (!node || path.length > 12)
                return
            result.push({path: path, rule: node, group: Array.isArray(node.rules)})
            if (Array.isArray(node.rules))
                node.rules.forEach(function(child, i) { walk(child, path.concat(i)) })
        }
        walk({conjunction: conjunction, rules: rules}, [])
        return result
    }

    function valid(rule, depth) {
        if (!rule || typeof rule !== "object" || depth > 12)
            return false
        if (Array.isArray(rule.rules))
            return ["and", "or"].indexOf(rule.conjunction) >= 0
                && rule.rules.every(function(child) { return control.valid(child, depth + 1) })
        return fieldNames.indexOf(rule.field) >= 0 && operators.indexOf(rule.operator) >= 0
            && (rule.value === null || typeof rule.value === "string" || typeof rule.value === "boolean"
                || typeof rule.value === "number" && isFinite(rule.value))
    }

    function edit(path, operation, value) {
        if (!enabled || !Array.isArray(path) || path.length > 12)
            return false
        let root
        try {
            root = JSON.parse(toJSON())
        } catch (error) {
            return false
        }
        let parent = null
        let node = root
        for (let i = 0; i < path.length; ++i) {
            if (!node || !Number.isInteger(path[i]) || !Array.isArray(node.rules))
                return false
            parent = node
            node = node.rules[path[i]]
        }
        if (!node)
            return false
        if (operation === "remove" && parent)
            parent.rules.splice(path[path.length - 1], 1)
        else if (operation === "append" && Array.isArray(node.rules))
            node.rules.push(value)
        else if (Array.isArray(node.rules) ? operation === "conjunction"
                 : ["field", "operator", "value"].indexOf(operation) >= 0)
            node[operation] = value
        else
            return false
        if (!valid(root, 0))
            return false
        conjunction = root.conjunction
        rules = root.rules
        rulesEdited(root)
        return true
    }

    function matches(record) {
        const root = {rules: rules, conjunction: conjunction}
        if (!record || !valid(root, 0))
            return false
        function check(rule) {
            if (Array.isArray(rule.rules))
                return !rule.rules.length || (rule.conjunction === "or"
                    ? rule.rules.some(check) : rule.rules.every(check))
            const a = record[rule.field]
            const b = rule.value
            if (rule.operator === "empty")
                return a === undefined || a === null || a === ""
            if (a === undefined || a === null || b === null)
                return rule.operator === "equals" ? a === b : rule.operator === "notEqual" && a !== b
            if (rule.operator === "contains")
                return String(a).toLowerCase().indexOf(String(b).toLowerCase()) >= 0
            if (rule.operator === "greater" || rule.operator === "less")
                return String(a).trim().length > 0 && String(b).trim().length > 0
                    && isFinite(a) && isFinite(b) && (rule.operator === "greater" ? Number(a) > Number(b)
                        : Number(a) < Number(b))
            return rule.operator === "equals" ? String(a) === String(b) : String(a) !== String(b)
        }
        return check(root)
    }

    implicitWidth: 520
    implicitHeight: Math.min(320, Math.max(40, list.contentHeight))
    contentItem: ListView {
        id: list

        clip: true
        spacing: 6
        model: control.rows
        delegate: Row {
            id: row

            readonly property var path: modelData.path
            readonly property var rule: modelData.rule
            readonly property real available: Math.max(0, width - 50)

            height: 34
            spacing: 4
            width: list.width - x
            x: Math.min(0.25 * list.width, path.length * 16)

            Loader {
                sourceComponent: modelData.group ? groupFields : ruleFields

                Component {
                    id: groupFields

                    Row {
                        spacing: row.spacing

                        ESelect {
                            width: Math.min(110, row.available * 0.34)
                            currentIndex: row.rule.conjunction === "or" ? 1 : 0
                            model: [ELocale.texts.FilterAll, ELocale.texts.FilterAny]

                            onActivated: function(index) {
                                control.updateRule(row.path, "conjunction", index ? "or" : "and")
                            }
                        }
                        EButton {
                            text: "+ " + ELocale.texts.FilterRule
                            width: Math.min(114, row.available * 0.30)
                            enabled: control.fieldNames.length > 0 && row.path.length < 12

                            onClicked: control.addRule("", "equals", "", row.path)
                        }
                        EButton {
                            enabled: row.path.length < 11
                            text: "+ " + ELocale.texts.FilterGroup
                            width: Math.min(114, row.available * 0.30)

                            onClicked: control.addGroup("or", row.path)
                        }
                    }
                }
                Component {
                    id: ruleFields

                    Row {
                        spacing: row.spacing

                        ESelect {
                            model: control.fieldNames
                            width: row.available * 0.3
                            currentIndex: control.fieldNames.indexOf(row.rule.field)

                            onActivated: function(index) {
                                control.updateRule(row.path, "field", control.fieldNames[index])
                            }
                        }
                        ESelect {
                            width: row.available * 0.34
                            currentIndex: control.operators.indexOf(row.rule.operator)
                            model: [ELocale.texts.FilterEq, ELocale.texts.FilterNe, ELocale.texts.FilterContains,
                                ELocale.texts.FilterGt, ELocale.texts.FilterLt, ELocale.texts.FilterEmpty]

                            onActivated: function(index) {
                                control.updateRule(row.path, "operator", control.operators[index])
                            }
                        }
                        EInput {
                            width: row.available * 0.36
                            enabled: row.rule.operator !== "empty"
                            text: row.rule.value === undefined || row.rule.value === null ? "" : String(row.rule.value)

                            onEditingFinished: if (text !== String(row.rule.value))
                                control.updateRule(row.path, "value", text)
                        }
                    }
                }
            }
            ETextButton {
                text: "−"
                width: 30
                visible: row.path.length > 0
                accessibleName: ELocale.texts.RemoveItem

                onClicked: control.removeRule(row.path)
            }
        }
    }
}
