import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

EInput {
    id: control

    property var value
    property var rows: []
    property var columns: []
    property string query: ""
    property int maxVisibleRows: 7
    property bool searchable: true
    property string valueRole: "id"
    property string labelRole: "label"

    readonly property alias popup: listPopup
    readonly property var filteredRows: filterRows()
    readonly property alias highlightedIndex: list.currentIndex
    readonly property var fields: Array.isArray(columns) && columns.length ? columns : [{key: labelRole, label: labelRole}]
    readonly property real tableWidth: Math.max(width, fields.reduce(function(sum, field) {
        return sum + Math.max(24, Number(field && field.width) || 120)
    }, 0))
    readonly property var currentRow: Array.isArray(rows) && value !== undefined
        ? rows.find(function(row) { return row && row[control.valueRole] === control.value }) || null : null

    signal changed(var value, var row)

    function cell(row, key) {
        return !row || row[key] === undefined || row[key] === null ? "" : String(row[key])
    }

    function open() {
        if (!enabled)
            return false
        query = ""
        listPopup.open()
        list.currentIndex = filteredRows.indexOf(currentRow)
        if (list.currentIndex < 0)
            step(1)
        return true
    }

    function selectRow(index) {
        const row = filteredRows[index]
        if (!enabled || !Number.isInteger(index) || !row || row.disabled || row[valueRole] === undefined)
            return false
        value = row[valueRole]
        listPopup.close()
        changed(value, row)
        return true
    }

    function step(delta) {
        const count = filteredRows.length
        for (let i = 1; i <= count; ++i) {
            const row = (list.currentIndex + delta * i + count) % count
            if (!filteredRows[row].disabled) {
                list.currentIndex = row
                list.positionViewAtIndex(row, ListView.Contain)
                return true
            }
        }
        return false
    }

    function filterRows() {
        const key = query.trim().toLowerCase()
        return Array.isArray(rows) ? rows.filter(function(row) {
            return row && row[control.valueRole] !== undefined
                && (!key || control.fields.some(function(field) {
                    return field && control.cell(row, field.key).toLowerCase().indexOf(key) >= 0
                }))
        }) : []
    }

    readOnly: true
    implicitWidth: 260
    clearableWhenReadOnly: true
    Keys.priority: Keys.BeforeItem
    suffixIcon: EIcons.CHEVRON_DOWN
    text: cell(currentRow, labelRole)

    onEnabledChanged: if (!enabled)
        listPopup.close()
    onCleared: {
        value = undefined
        query = ""
        changed(value, null)
    }
    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Down || event.key === Qt.Key_Return || event.key === Qt.Key_Space)
            event.accepted = open()
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        anchors.rightMargin: control.clearable && control.text ? 34 : 0

        onClicked: control.open()
    }
    PickerPopup {
        id: listPopup

        padding: 6
        width: Math.max(control.width, control.tableWidth + 12)
        contentItem: Column {
            spacing: 4

            EInput {
                id: search

                text: control.query
                width: parent.width
                visible: control.searchable
                Keys.priority: Keys.BeforeItem
                placeholderText: ELocale.texts.Search

                Keys.onUpPressed: control.step(-1)
                Keys.onDownPressed: control.step(1)
                Keys.onEnterPressed: control.selectRow(list.currentIndex)
                Keys.onReturnPressed: control.selectRow(list.currentIndex)
                onTextEdited: {
                    control.query = text
                    list.currentIndex = -1
                    control.step(1)
                }
            }
            Loader {
                property var record: null

                width: parent.width
                sourceComponent: cells
            }
            ListView {
                id: list

                clip: true
                width: parent.width
                keyNavigationEnabled: false
                model: control.filteredRows
                ScrollBar.vertical: ScrollBar {}
                height: 34 * Math.min(Math.max(1, control.maxVisibleRows), Math.max(count, 1))
                delegate: ItemDelegate {
                    height: 34
                    padding: 0
                    width: list.width
                    enabled: !modelData.disabled
                    highlighted: ListView.isCurrentItem
                    contentItem: Loader {
                        property var record: modelData

                        sourceComponent: cells
                    }

                    onClicked: control.selectRow(index)
                }

                Keys.onUpPressed: control.step(-1)
                Keys.onDownPressed: control.step(1)
                Keys.onEnterPressed: control.selectRow(currentIndex)
                Keys.onReturnPressed: control.selectRow(currentIndex)
            }
        }

        onOpened: if (control.searchable)
            search.forceActiveFocus()
        else
            list.forceActiveFocus()
    }
    Component {
        id: cells

        Row {
            id: line

            height: 32

            Repeater {
                model: control.fields

                EText {
                    leftPadding: 8
                    rightPadding: 6
                    font.bold: !record
                    height: line.height
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    verticalAlignment: Text.AlignVCenter
                    width: Math.max(24, Number(modelData && modelData.width) || 120)
                    text: !modelData ? "" : record ? control.cell(record, modelData.key)
                        : String(modelData.label || modelData.key || "")
                }
            }
        }
    }
}
