import EUI 1.0
import EUI.Private 1.0
import "." as FormControls
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQml 2.15
import QtQuick.Controls 2.15

ComboBox {
    id: control

    property var value
    property string query: ""
    property int debounce: 300
    property bool remote: false
    property bool loading: false
    property bool multiple: false
    property int multipleLimit: 0
    property bool clearable: false
    property string indentRole: ""
    property var filterMethod: null
    property bool filterable: false
    property int maxCollapseTags: 1
    property var remoteMethod: null
    property bool allowCreate: false
    property bool collapseTags: false
    property bool validateEvent: true
    property string valueKey: "value"
    property bool reserveKeyword: true
    property Component popupFooter: null
    property Component popupHeader: null
    property Component tagDelegate: null
    property string validationMessage: ""
    property Component optionDelegate: null
    property int size: EControlConfig.sizeFor(control)
    property int validationState: EValidationState.None
    property string loadingText: EControlConfig.textFor(control, "Loading", ELocale.texts)
    property var valueOnClear: EControlConfig.valueFor(control, "valueOnClear", undefined)
    property string noDataText: EControlConfig.textFor(control, "NoOptions", ELocale.texts)
    property var emptyValues: EControlConfig.valueFor(control, "emptyValues", [undefined, null, ""])
    property string noMatchText: EControlConfig.textFor(control, "NoMatchingResults2", ELocale.texts)
    property string placeholderText: EControlConfig.textFor(control, "SelectAnOption", ELocale.texts)

    readonly property var sourceOptions: advanced ? normalizedOptions() : []
    readonly property var selectedValues: multiple && Array.isArray(value) ? value : []
    readonly property bool hasValidationError: validationState === EValidationState.Error
    readonly property bool empty: multiple ? selectedValues.length === 0 : isEmptyValue(value)
    readonly property bool advanced: multiple || filterable || remote || grouped || optionDelegate !== null
    readonly property bool grouped: Array.isArray(model) && model.some(function(item) {
        return item && Array.isArray(item.options)
    })
    readonly property var visibleOptions: {
        const result = sourceOptions.filter(function(option) {
            if (option.group || remote || !filterable || !query)
                return true
            return typeof filterMethod === "function" ? filterMethod(query, option.raw)
                : option.label.toLowerCase().indexOf(query.toLowerCase()) >= 0
        })
        if (filterable && allowCreate && query.trim().length > 0
                && !sourceOptions.some(function(option) {
                    return option.label === query.trim()
                }))
            result.unshift({ label: query.trim(), value: query.trim(), disabled: false, created: true })
        return result.filter(function(option, index) {
            if (!option.group)
                return true
            return index + 1 < result.length && !result[index + 1].group
        })
    }

    signal cleared()
    signal changed(var value)
    signal removedTag(var value)
    signal searchFailed(string message)

    function activateOption(key) {
        return selectValue(key)
    }

    function isEmptyValue(key) {
        return Array.isArray(emptyValues) && emptyValues.some(function(item) {
            return valuesEqual(item, key)
        })
    }

    function isSelected(key) {
        return multiple ? selectedValues.some(function(item) {
            return valuesEqual(item, key)
        })
            : valuesEqual(value, key)
    }

    function clear() {
        EValueUtils.setCurrentIndex(control, -1)
        EValueUtils.setControlValue(control, multiple ? []
            : typeof valueOnClear === "function" ? valueOnClear() : valueOnClear)
        query = ""
        cleared()
        changed(value)
    }

    function chooseHighlighted() {
        if (optionList.currentIndex < 0)
            highlightOption(1)
        const option = visibleOptions[optionList.currentIndex]
        return option && !option.group && !option.disabled ? activateOption(option.value) : false
    }

    function valuesEqual(left, right) {
        if (left === right)
            return true
        return left !== null && right !== null && typeof left === "object" && typeof right === "object"
            && left[valueKey] !== undefined && left[valueKey] === right[valueKey]
    }

    function labelFor(key) {
        const options = advanced ? sourceOptions : normalizedOptions()
        const item = options.find(function(item) {
            return !item.group && valuesEqual(item.value, key)
        })
        return item ? item.label : String(key === undefined || key === null ? "" : key)
    }

    function removeValue(key) {
        if (!enabled || loading || !multiple)
            return false
        const values = selectedValues.filter(function(item) {
            return !valuesEqual(item, key)
        })
        if (values.length === selectedValues.length)
            return false
        EValueUtils.setControlValue(control, values)
        removedTag(key)
        changed(value)
        return true
    }

    function highlightOption(direction) {
        const options = visibleOptions
        let next = optionList.currentIndex + direction
        if (!enabled || loading || !direction)
            return false
        if (optionList.currentIndex < 0)
            next = direction > 0 ? 0 : options.length - 1
        while (next >= 0 && next < options.length) {
            if (!options[next].group && !options[next].disabled) {
                optionList.currentIndex = next
                optionList.positionViewAtIndex(next, ListView.Contain)
                return true
            }
            next += direction
        }
        return false
    }

    function selectValue(key) {
        if (!enabled || loading)
            return false
        const options = advanced ? sourceOptions : normalizedOptions()
        const option = options.find(function(item) {
            return !item.group && valuesEqual(item.value, key)
        })
        if (!option && !(filterable && allowCreate && String(key) === query.trim()))
            return false
        if (option && option.disabled)
            return false
        if (multiple) {
            if (isSelected(key))
                return removeValue(key)
            if (multipleLimit > 0 && selectedValues.length >= multipleLimit)
                return false
            EValueUtils.setControlValue(control, selectedValues.concat([key]))
        } else {
            if (!grouped)
                EValueUtils.setCurrentIndex(control, internal.indexFor(key))
            EValueUtils.setControlValue(control, key)
            popup.close()
        }
        if (!reserveKeyword)
            query = ""
        changed(value)
        return true
    }

    function requestRemote() {
        if (!remote || typeof remoteMethod !== "function")
            return
        remoteTimer.stop()
        const revision = ++internal.remoteRevision
        internal.searching = true
        if (revision !== internal.remoteRevision)
            return
        function finish(options, error) {
            if (!internal || revision !== internal.remoteRevision || !internal.searching)
                return
            internal.searching = false
            if (revision !== internal.remoteRevision)
                return
            if (Array.isArray(options))
                EValueUtils.setControlModel(control, options)
            if (error)
                searchFailed(String(error))
        }

        try {
            const result = remoteMethod(query)
            if (result && typeof result.then === "function")
                result.then(function(options) {
                    finish(options, "")
                }, function(error) {
                    finish(null, error)
                })
            else
                finish(result, "")
        } catch (error) {
            finish(null, error)
        }
    }

    function normalizedOptions() {
        const result = []
        const source = Array.isArray(model) ? model : null
        function append(item, inheritedDisabled, sourceIndex, ancestors) {
            if (item === undefined || item === null || ancestors && ancestors.indexOf(item) >= 0)
                return
            if (typeof item === "object" && Array.isArray(item.options)) {
                result.push({ label: String(item.label || ""), group: true, disabled: true })
                for (let index = 0; index < item.options.length; ++index)
                    append(item.options[index], inheritedDisabled
                        || item.disabled, -1, (ancestors || []).concat([item]))
                return
            }
            const object = typeof item === "object"
            const label = object ? item[textRole || "label"] : item
            const key = object ? (valueRole ? item[valueRole] : item) : item
            if (label === undefined)
                return
            result.push({ label: String(label), value: key, raw: item,
                disabled: Boolean(inheritedDisabled || (object && item.disabled)), sourceIndex: sourceIndex })
        }
        if (source) {
            for (let index = 0; index < source.length; ++index)
                append(source[index], false, index)
        } else {
            for (let index = 0; index < count; ++index)
                append(model && typeof model.get === "function" ? model.get(index)
                    : { label: textAt(index), value: valueAt(index) }, false, index)
        }
        return result
    }

    currentIndex: -1
    hoverEnabled: true
    implicitWidth: 200
    Accessible.description: validationMessage
    Accessible.name: currentIndex < 0 ? placeholderText : currentText
    font.pixelSize: EDefaultConfig.controlFontPixelSize(control.size)
    implicitHeight: Math.max(EDefaultConfig.controlHeight(size), Math.ceil(implicitContentHeight) + 4)
    rightPadding: multiple && collapseTags ? leftPadding + 28 : EDefaultConfig.horizontalPadding(size) + 28
    background: FieldSurface {
        hovered: control.hovered
        validationState: control.validationState
        focused: control.activeFocus || control.popup.visible
    }
    leftPadding: multiple && collapseTags ? Math.min(EDefaultConfig.horizontalPadding(size),
        Math.max(4, Math.floor((width - 80) / 2))) : EDefaultConfig.horizontalPadding(size)
    delegate: OptionDelegate {
        size: control.size
        text: control.textAt(index)
        baseWeight: control.font.weight
        font.pixelSize: control.font.pixelSize
        selected: control.currentIndex === index
        highlighted: control.highlightedIndex === index
        enabled: !control.loading && !internal.disabledAt(index)
        width: ListView.view ? ListView.view.width : control.width
        leftPadding: EDefaultConfig.horizontalPadding(control.size) + 8
            + (control.indentRole && typeof modelData !== "undefined" && modelData
            ? Math.max(0, Number(modelData[control.indentRole]) || 0) * 16 : 0)
    }
    indicator: EIcon {
        width: 16
        height: 16
        iconSize: 14
        y: (control.height - height) / 2
        x: control.width - width - control.leftPadding
        rotation: control.popup.visible && iconSource === EIcons.CHEVRON_DOWN ? 180 : 0
        iconSource: control.clearable && !control.empty && control.hovered
            ? EIcons.CIRCLE_XMARK : EIcons.CHEVRON_DOWN
        color: control.enabled ? EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
            : EPaletteManager.ThemePalette.textDisabled(ETheme.dark)

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            enabled: control.enabled && !control.loading && control.clearable && !control.empty

            onClicked: control.clear()
        }
    }
    contentItem: Item {
        implicitHeight: control.multiple && control.selectedValues.length > 0
            ? tags.implicitHeight + 8 : fieldLabel.implicitHeight

        EText {
            id: fieldLabel

            font: control.font
            anchors.fill: parent
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            visible: !control.multiple || control.selectedValues.length === 0
            text: control.multiple || control.currentIndex < 0
                ? (control.advanced && !control.empty && !control.multiple
                    ? control.labelFor(control.value) : control.placeholderText) : control.displayText
            color: !control.enabled ? EPaletteManager.ThemePalette.textDisabled(ETheme.dark)
                : control.empty
                    ? EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
                    : EPaletteManager.ThemePalette.textRegular(ETheme.dark)
        }
        Flow {
            id: tags

            spacing: 4
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            visible: control.multiple && control.selectedValues.length > 0

            Repeater {
                model: control.collapseTags
                    ? control.selectedValues.slice(0, Math.max(1, control.maxCollapseTags))
                    : control.selectedValues
                delegate: Loader {
                    readonly property var key: modelData
                    readonly property string label: control.labelFor(key)
                    readonly property real contentWidth: item ? item.implicitWidth : 0
                    readonly property real contentHeight: item ? item.implicitHeight : 0

                    function remove() {
                        return control.removeValue(key)
                    }

                    height: contentHeight
                    width: Math.min(contentWidth, tags.width)
                    sourceComponent: control.tagDelegate || standardTag
                }
            }
            ETag {
                id: counter

                size: EStyle.Small
                width: Math.min(implicitWidth, tags.width)
                text: "+" + Math.max(0, control.selectedValues.length - Math.max(1, control.maxCollapseTags))
                visible: control.collapseTags
                    && control.selectedValues.length > Math.max(1, control.maxCollapseTags)
                font.pixelSize: Math.min(internal.tagFontSize, Math.max(10, Math.floor(control.font.pixelSize
                    * (tags.width - leftPadding - rightPadding) / Math.max(1, counterMetrics.advanceWidth))))

                TextMetrics {
                    id: counterMetrics

                    font: control.font
                    text: counter.text
                }
            }
        }
    }
    popup: PickerPopup {
        padding: 0
        topPadding: 6
        bottomPadding: 6
        font: control.font
        width: control.width
        implicitHeight: popupColumn.implicitHeight + 12
        contentItem: Column {
            id: popupColumn

            spacing: 6

            Loader {
                width: parent.width
                active: control.popupHeader !== null
                sourceComponent: control.popupHeader
            }
            FormControls.EInput {
                id: searchInput

                font: control.font
                text: control.query
                width: parent.width
                visible: control.filterable
                objectName: "selectSearchInput"
                placeholderText: control.placeholderText

                onTextEdited: control.query = text
                Keys.onPressed: function(event) {
                    if (event.key === Qt.Key_Down) {
                        control.highlightOption(1)
                        event.accepted = true
                    } else if (event.key === Qt.Key_Up) {
                        control.highlightOption(-1)
                        event.accepted = true
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        control.chooseHighlighted()
                        event.accepted = true
                    }
                }
            }
            ListView {
                id: optionList

                clip: true
                width: parent.width
                objectName: "selectOptionList"
                ScrollBar.vertical: ScrollHandle {}
                contentItem.visible: !control.loading
                currentIndex: control.advanced ? -1 : control.highlightedIndex
                delegate: control.advanced ? advancedLoader : control.delegate
                height: Math.min(Math.max(40, contentHeight, emptyLabel.implicitHeight + 4), 228)
                model: !control.popup.visible ? null : control.advanced
                    ? control.visibleOptions : control.delegateModel

                EText {
                    id: emptyLabel

                    font: control.font
                    parent: optionList
                    elide: Text.ElideRight
                    anchors.centerIn: parent
                    width: Math.max(0, parent.width - 12)
                    horizontalAlignment: Text.AlignHCenter
                    visible: control.loading || optionList.count === 0
                    color: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
                    text: control.loading ? control.loadingText
                        : control.query.length > 0 ? control.noMatchText : control.noDataText
                }
            }
            Loader {
                width: parent.width
                active: control.popupFooter !== null
                sourceComponent: control.popupFooter
            }
        }

        onAboutToHide: if (searchInput.activeFocus && control.enabled)
            control.forceActiveFocus()
        onOpened: {
            const current = optionList.currentItem
            if (control.advanced)
                optionList.currentIndex = -1
            else if (current && current.y + current.height <= optionList.originY + optionList.height)
                optionList.positionViewAtBeginning()
            if (control.filterable)
                searchInput.forceActiveFocus()
        }
    }

    onRemoteChanged: internal.cancelSearch()
    onEnabledChanged: if (!enabled)
        popup.close()
    onRemoteMethodChanged: internal.cancelSearch()
    onValueRoleChanged: if (internal.completed)
        internal.syncIndex()
    onQueryChanged: {
        ++internal.remoteRevision
        if (remote)
            remoteTimer.restart()
    }
    onDelegateModelChanged: if (internal.completed)
        internal.replacingModel = true
    onModelChanged: {
        if (internal.completed) {
            internal.syncIndex()
            internal.replacingModel = false
        }
    }
    onLoadingChanged: if (loading && pressed) {
        internal.cancelKey = true
        EValueUtils.cancelPress(control)
    }
    onMultipleChanged: if (internal.completed)
        EValueUtils.setControlValue(control, multiple ? [] : undefined)
    onCountChanged: if (internal.completed && !internal.replacingModel && currentIndex < 0 && value !== undefined)
        internal.syncIndex()
    onActivated: function(index) {
        if (!multiple && !grouped && !loading && index >= 0 && !internal.disabledAt(index))
            changed(internal.keyAt(index))
    }
    onCurrentValueChanged: {
        if (internal.completed && !internal.replacingModel && !internal.syncing && !valuesEqual(value, currentValue))
            internal.syncIndex()
    }
    onValueChanged: {
        if (multiple && !Array.isArray(value))
            EValueUtils.setControlValue(control, [])
        else if (internal.completed && !internal.replacingModel && !valuesEqual(value, currentValue))
            internal.syncIndex()
    }
    Component.onCompleted: {
        internal.completed = true
        if (multiple) {
            if (!Array.isArray(value))
                EValueUtils.setControlValue(control, [])
        } else if (value !== undefined)
            internal.syncIndex()
        else if (currentIndex >= 0)
            EValueUtils.setControlValue(control, internal.keyAt(currentIndex))
    }
    onCurrentIndexChanged: {
        if (!internal.completed || internal.replacingModel || internal.syncing || multiple || grouped
            || count === 0 || (advanced && currentIndex < 0))
            return
        const selected = internal.keyAt(currentIndex)
        if (!valuesEqual(value, selected))
            EValueUtils.setControlValue(control, selected)
    }
    Keys.onReleased: function(event) {
        if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].indexOf(event.key) < 0)
            return
        if (internal.cancelKey || loading || (popup.visible && (advanced || internal.disabledAt(highlightedIndex)))) {
            event.accepted = true
            if (pressed)
                EValueUtils.cancelPress(control)
        }
        internal.cancelKey = false
    }
    Keys.onPressed: function(event) {
        const confirm = [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].indexOf(event.key) >= 0
        if (confirm && !event.isAutoRepeat)
            internal.cancelKey = loading
        if (loading) {
            event.accepted = [Qt.Key_Escape, Qt.Key_Tab, Qt.Key_Backtab].indexOf(event.key) < 0
            return
        }
        if (inputMethodComposing || (filterable && popup.visible))
            return
        if (popup.visible && advanced && confirm) {
            internal.cancelKey = true
            if (!event.isAutoRepeat)
                chooseHighlighted()
            event.accepted = true
        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
            const step = event.key === Qt.Key_Down ? 1 : -1
            if (multiple || grouped || (advanced && popup.visible)) {
                if (!popup.visible)
                    popup.open()
                highlightOption(step)
                event.accepted = true
            } else
                event.accepted = internal.skipDisabled(step)
        } else if (!editable && (event.key === Qt.Key_Home || event.key === Qt.Key_End)) {
            const first = event.key === Qt.Key_Home
            if (advanced && popup.visible) {
                optionList.currentIndex = -1
                highlightOption(first ? 1 : -1)
                event.accepted = true
            } else
                event.accepted = multiple || grouped || (first ? internal.skipDisabled(1, 0)
                    : internal.skipDisabled(-1, count - 1))
        } else if (!editable && event.text.trim() && event.text.charCodeAt(0) >= 32
            && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier)))
            event.accepted = multiple || grouped || internal.matchPrefix(event.text)
    }

    Connections {
        function onDataChanged() {
            if (internal.completed && control.currentIndex < 0 && control.value !== undefined)
                internal.syncIndex()
        }

        target: control.model && typeof control.model.get === "function" && control.model.dataChanged
            ? control.model : null
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        enabled: control.wheelEnabled && !control.popup.visible

        onWheel: function(wheel) {
            wheel.accepted = control.loading || control.multiple || control.grouped
                || internal.skipDisabled(wheel.angleDelta.y < 0 ? 1 : -1)
        }
    }
    Binding {
        value: true
        target: control
        property: "loading"
        when: internal.searching
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        id: indexUpdate

        when: false
        target: control
        property: "currentIndex"
        restoreMode: Binding.RestoreBinding
    }
    Timer {
        id: remoteTimer

        interval: Math.max(0, control.debounce)

        onTriggered: control.requestRemote()
    }
    Component {
        id: advancedLoader

        Loader {
            readonly property var option: modelData
            readonly property bool selected: control.isSelected(option.value)

            width: optionList.width
            sourceComponent: control.optionDelegate || advancedOption
            height: item ? item.implicitHeight : EDefaultConfig.controlHeight(control.size)
        }
    }
    Component {
        id: advancedOption

        OptionDelegate {
            readonly property var option: parent.option

            size: control.size
            text: option.label
            width: parent.width
            selected: parent.selected
            baseWeight: control.font.weight
            font.pixelSize: control.font.pixelSize
            highlighted: parent === optionList.currentItem
            enabled: control.enabled && !control.loading && !option.disabled && !option.group
            leftPadding: EDefaultConfig.horizontalPadding(control.size) + 8
                + (control.indentRole && option.raw
                    ? Math.max(0, Number(option.raw[control.indentRole]) || 0) * 16
                    : 0)

            onClicked: control.activateOption(option.value)
        }
    }
    QtObject {
        id: internal

        property bool syncing: false
        property bool cancelKey: false
        property bool completed: false
        property int remoteRevision: 0
        property bool searching: false
        property bool replacingModel: false

        readonly property int tagFontSize: control.font.pixelSize > EDefaultConfig.controlFontPixelSize(EStyle.Medium)
            ? control.font.pixelSize : Math.min(control.font.pixelSize, EDefaultConfig.controlFontPixelSize(EStyle.Small))

        function cancelSearch() {
            remoteTimer.stop()
            ++remoteRevision
            searching = false
        }

        function keyAt(index) {
            if (index < 0 || index >= control.count)
                return undefined
            return !control.valueRole && Array.isArray(control.model)
                ? control.model[index] : control.valueAt(index)
        }

        function disabledAt(index) {
            const model = control.model
            const item = index < 0 || index >= control.count ? null
                : model && typeof model.get === "function" ? model.get(index) : model && model[index]
            return !!(item && item.disabled)
        }

        function indexFor(key) {
            if (key === undefined)
                return -1
            if (key && typeof key === "object" && Array.isArray(control.model))
                return control.model.findIndex(function(item, index) {
                    return control.valuesEqual(key, keyAt(index))
                })
            return control.indexOfValue(key)
        }

        function skipDisabled(step, first) {
            const open = control.popup.visible
            const start = open ? control.highlightedIndex : control.currentIndex
            let index = first === undefined ? start + step : first
            if (!disabledAt(index))
                return false
            do {
                index += step
            } while (disabledAt(index))
            moveTo(index, start)
            return true
        }

        function matchPrefix(text) {
            const start = control.popup.visible ? control.highlightedIndex : control.currentIndex
            const prefix = text.toLowerCase()
            for (let offset = 1; offset <= control.count; ++offset) {
                const index = (start + offset) % control.count
                if (control.textAt(index).toLowerCase().indexOf(prefix) === 0 && !disabledAt(index)) {
                    moveTo(index, start)
                    break
                }
            }
            return true
        }

        function moveTo(index, start) {
            if (index < 0 || index >= control.count || index === start)
                return
            if (control.popup.visible) {
                for (let i = 0; i < Math.abs(index - start); ++i)
                    index > start ? control.incrementCurrentIndex() : control.decrementCurrentIndex()
            } else if (!control.multiple && !control.grouped) {
                EValueUtils.setCurrentIndex(control, index)
                control.activated(index)
            }
        }

        function syncIndex() {
            if (control.multiple || control.grouped)
                return
            const index = indexFor(control.value)
            if (index === control.currentIndex)
                return
            syncing = true
            indexUpdate.value = index
            indexUpdate.when = true
            indexUpdate.when = false
            syncing = false
            if (control.currentIndex !== index && control.currentIndex >= 0)
                EValueUtils.setControlValue(control, keyAt(control.currentIndex))
        }
    }
    Component {
        id: standardTag

        ETag {
            size: EStyle.Small
            text: parent.label
            font.pixelSize: internal.tagFontSize
            closable: control.enabled && !control.loading

            onClosed: parent.remove()
        }
    }
}
