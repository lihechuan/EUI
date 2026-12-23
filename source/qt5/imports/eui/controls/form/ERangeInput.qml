import EUI 1.0
import QtQuick 2.15

Item {
    id: control

    property real step: 1
    property real minimum: 0
    property string unit: ""
    property int precision: 0
    property real maximum: 100
    property bool allowEmpty: true
    property string separator: "–"
    property var value: [null, null]
    property string endPlaceholder: ELocale.texts.UpperLimit
    property string startPlaceholder: ELocale.texts.LowerLimit

    readonly property bool valid: !validationMessage.length
    readonly property var endValue: Array.isArray(value) ? value[1] : null
    readonly property var startValue: Array.isArray(value) ? value[0] : null
    readonly property string validationMessage: state.error || check(startValue, endValue)

    signal invalid(string message)
    signal rangeChanged(var start, var end)

    function clear() {
        return commit(null, null)
    }

    function check(start, end) {
        if ((!allowEmpty && (start === null || end === null))
                || !isFinite(minimum) || !isFinite(maximum) || minimum > maximum)
            return ELocale.texts.InvalidRange
        const sides = [start, end]
        for (let i = 0; i < 2; ++i) {
            const n = sides[i]
            if (n !== null && (typeof n !== "number" || !isFinite(n) || n < minimum || n > maximum))
                return ELocale.texts.InvalidRange
        }
        return start !== null && end !== null && start > end ? ELocale.texts.RangeOrderError : ""
    }

    function commit(start, end) {
        if (!enabled)
            return false
        function parse(n) {
            if (n === null || n === undefined || typeof n === "string" && !n.trim().length)
                return null
            if (typeof n !== "number" && (typeof n !== "string"
                    || !/^[+-]?(?:\d+\.?\d*|\.\d+)$/.test(n.trim())))
                return NaN
            return Number(Number(n).toFixed(Math.max(0, Math.min(12, precision))))
        }
        const first = parse(start)
        const last = parse(end)
        state.error = check(first, last)
        if (state.error) {
            invalid(state.error)
            return false
        }
        value = [first, last]
        rangeChanged(first, last)
        return true
    }

    implicitWidth: 300
    implicitHeight: inputs.implicitHeight

    onValueChanged: state.error = ""

    QtObject {
        id: state

        property string error: ""
    }
    Row {
        id: inputs

        spacing: 8
        width: control.width

        Repeater {
            model: 2
            delegate: Item {
                height: field.implicitHeight
                width: Math.max(0, (control.width - 8) / 2)

                EInput {
                    id: field

                    readonly property var amount: index === 0 ? control.startValue : control.endValue

                    clearable: control.allowEmpty
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    validationMessage: control.validationMessage
                    width: Math.max(0, parent.width - suffix.width)
                    text: amount === null || amount === undefined ? "" : String(amount)
                    validationState: control.valid ? EValidationState.None : EValidationState.Error
                    placeholderText: index === 0 ? control.startPlaceholder : control.endPlaceholder

                    onCleared: control.commit(index === 0 ? null : control.startValue,
                        index === 1 ? null : control.endValue)
                    onEditingFinished: {
                        control.commit(index === 0 ? text : control.startValue,
                            index === 1 ? text : control.endValue)
                        text = Qt.binding(function() { return amount === null ? "" : String(amount) })
                    }
                    Keys.onPressed: function(event) {
                        if (event.key !== Qt.Key_Up && event.key !== Qt.Key_Down)
                            return
                        const next = (text.length ? Number(text) : 0)
                            + (event.key === Qt.Key_Up ? 1 : -1) * control.step
                        control.commit(index === 0 ? next : control.startValue,
                            index === 1 ? next : control.endValue)
                        event.accepted = true
                    }
                }
                EText {
                    id: suffix

                    leftPadding: 4
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: control.unit + (index === 0 ? " " + control.separator : "")
                }
            }
        }
    }
}
