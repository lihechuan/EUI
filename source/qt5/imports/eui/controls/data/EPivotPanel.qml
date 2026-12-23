import EUI 1.0
import "private/TableOperations.js" as Operations
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property var rows: []
    property var fields: []
    property var filters: ({})
    property var rowFields: []
    property string method: "sum"
    property bool showTable: true
    property string valueField: ""
    property string columnField: ""

    readonly property var result: compute()
    readonly property var methods: ["sum", "count", "avg", "max", "min", "distinct"]
    readonly property var available: Array.isArray(fields) && fields.length ? fields.filter(function(key) {
        return typeof key === "string" && key && key !== "constructor" && key !== "__proto__"
            && key !== "prototype" && key.indexOf(".") < 0
    }) : []

    signal configured()

    function filter(field, value) {
        if (!enabled || available.indexOf(field) < 0)
            return false
        const next = Object.assign({}, filters)
        if (value === undefined)
            delete next[field]
        else
            next[field] = value
        filters = next
        configured()
        return true
    }

    function assign(role, key) {
        if (!enabled || available.indexOf(key) < 0)
            return false
        if (role === "row") {
            if (!Array.isArray(rowFields) || rowFields.indexOf(key) < 0)
                rowFields = (Array.isArray(rowFields) ? rowFields : []).concat([key])
            else
                rowFields = rowFields.filter(function(item) { return item !== key })
        } else if (role === "column") {
            columnField = key
        } else if (role === "value") {
            valueField = key
        } else {
            return false
        }
        configured()
        return true
    }

    function compute() {
        const empty = {columns: [], rows: []}
        if (!Array.isArray(rows) || !Array.isArray(rowFields) || !rowFields.length
            || methods.indexOf(method) < 0 || available.indexOf(columnField) < 0
            || available.indexOf(valueField) < 0
            || rowFields.some(function(field) { return control.available.indexOf(field) < 0 }))
            return empty
        const keys = Object.keys(filters || {})
        const source = rows.filter(function(row) {
            return row && typeof row === "object" && keys.every(function(key) {
                const filter = control.filters[key]
                return Array.isArray(filter) ? filter.indexOf(row[key]) >= 0 : row[key] === filter
            })
        })
        const owner = {allRows: source.map(function(row) { return {row: row} })}
        return Operations.pivot(owner, rowFields, columnField, valueField, method)
    }

    implicitWidth: 620
    implicitHeight: settings.implicitHeight + (showTable ? 206 : 0)

    Column {
        id: settings

        spacing: 8
        width: parent.width

        Flow {
            spacing: 6
            width: parent.width

            Repeater {
                model: control.available

                ETag {
                    id: chip

                    readonly property string key: modelData

                    text: key
                    z: drag.pressed ? 2 : 0
                    Drag.hotSpot.x: width / 2
                    Drag.hotSpot.y: height / 2
                    Drag.active: drag.drag.active

                    MouseArea {
                        id: drag

                        property point origin

                        drag.target: chip
                        anchors.fill: parent
                        cursorShape: Qt.OpenHandCursor

                        onPressed: origin = Qt.point(chip.x, chip.y)
                        onReleased: {
                            chip.Drag.drop()
                            chip.x = origin.x
                            chip.y = origin.y
                        }
                    }
                }
            }
        }
        Flow {
            spacing: 6
            width: parent.width

            Repeater {
                model: ["row", "column", "value"]

                DropArea {
                    id: slot

                    readonly property string fieldRole: modelData

                    height: fieldBox.implicitHeight
                    width: Math.max(112, (settings.width - 18) * 0.25)

                    onDropped: function(drop) {
                        if (drop.source && control.assign(fieldRole, drop.source.key))
                            drop.acceptProposedAction()
                    }

                    ESelect {
                        id: fieldBox

                        collapseTags: true
                        size: EStyle.Small
                        width: parent.width
                        model: control.available
                        multiple: slot.fieldRole === "row"
                        placeholderText: [ELocale.texts.PivotRows, ELocale.texts.PivotColumns,
                            ELocale.texts.PivotValues][index]
                        value: multiple ? control.rowFields
                            : slot.fieldRole === "column" ? control.columnField : control.valueField

                        onChanged: function(value) {
                            if (multiple) {
                                control.rowFields = value
                                control.configured()
                            } else {
                                control.assign(slot.fieldRole, value)
                            }
                        }
                    }
                    Rectangle {
                        border.width: 2
                        anchors.fill: parent
                        color: "transparent"
                        visible: slot.containsDrag
                        border.color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                    }
                }
            }
            ESelect {
                size: EStyle.Small
                model: control.methods
                width: Math.max(112, (settings.width - 18) * 0.25)
                currentIndex: control.methods.indexOf(control.method)

                onActivated: function(index) {
                    control.method = control.methods[index]
                    control.configured()
                }
            }
        }
        Row {
            spacing: 6

            ESelect {
                id: filterKey

                currentIndex: -1
                size: EStyle.Small
                model: control.available
                placeholderText: ELocale.texts.PivotFilter
                width: Math.min(155, control.width * 0.35)

                onActivated: filterValue.currentIndex = -1
            }
            ESelect {
                id: filterValue

                readonly property var source: Array.isArray(control.rows) && filterKey.currentText
                    ? control.rows.reduce(function(out, row) {
                        const value = row ? row[filterKey.currentText] : undefined
                        if (value !== undefined && out.indexOf(value) < 0)
                            out.push(value)
                        return out
                    }, []) : []

                currentIndex: -1
                size: EStyle.Small
                model: source.map(String)
                enabled: filterKey.currentIndex >= 0
                width: Math.min(155, control.width * 0.35)

                onActivated: function(index) { control.filter(filterKey.currentText, source[index]) }
            }
            EButton {
                size: EStyle.Small
                text: ELocale.texts.Clear

                onClicked: {
                    control.filters = ({})
                    filterKey.currentIndex = -1
                    filterValue.currentIndex = -1
                    control.configured()
                }
            }
        }
    }
    ETable {
        width: parent.width
        model: control.result.rows
        visible: control.showTable
        y: settings.implicitHeight + 8
        columns: control.result.columns
        height: Math.max(0, parent.height - y)
    }
}
