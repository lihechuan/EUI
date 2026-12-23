import EUI 1.0
import EUI.Private 1.0
import "." as FormControls
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Controls 2.15

EButton {
    id: control

    property var predefine: []
    property bool clearable: true
    property real gradientAngle: 0
    property bool showAlpha: false
    property bool showButtons: true
    property bool validateEvent: true
    property string colorFormat: "hex"
    property bool commitOnConfirm: false
    property bool gradientEnabled: false
    property var valueOnClear: EControlConfig.valueFor(control, "valueOnClear", "")
    property var gradientStops: [{position: 0, color: "#409eff"}, {position: 1, color: "#67c23a"}]
    property var value: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary).toString()
    property var emptyValues: EControlConfig.valueFor(control, "emptyValues", [undefined, null, ""])

    readonly property alias popup: colorPopup
    readonly property int currentStop: colorPopup.selectedStop

    signal cleared()
    signal changed(var value)
    signal confirmed(var value)
    signal picked(string value)
    signal activeChanged(var value)
    signal popupVisibleChanged(bool visible)
    signal gradientEdited(var stops, real angle)
    signal gradientConfirmed(var stops, real angle)

    function hide() {
        colorPopup.close()
    }

    function cancel() {
        return colorPanel.cancel()
    }

    function show() {
        if (enabled)
            colorPopup.open()
    }

    function confirm() {
        return colorPanel.confirm()
    }

    function clear() {
        return !gradientEnabled && colorPanel.clear()
    }

    function stopAt(index) {
        return Array.isArray(gradientStops) && Number.isInteger(index) && index >= 0
            && index < gradientStops.length ? gradientStops[index] : null
    }

    function removeStop(index) {
        if (!stopAt(index) || gradientStops.length <= 2)
            return false
        const next = gradientStops.slice()
        next.splice(index, 1)
        return setGradient(next, gradientAngle)
    }

    function selectStop(index) {
        const stop = stopAt(index)
        if (!enabled || !stop || !colorPanel.parseColor(stop.color))
            return false
        colorPopup.selectedStop = index
        if (gradientEnabled)
            colorPanel.value = stop.color
        return true
    }

    function setStop(index, position, color) {
        if (!Array.isArray(gradientStops) || !Number.isInteger(index) || index < 0 || index > gradientStops.length)
            return false
        const next = gradientStops.slice()
        const stop = {position: position, color: color}
        next[index] = stop
        next.sort(function(a, b) { return a.position - b.position })
        if (!setGradient(next, gradientAngle))
            return false
        return selectStop(next.indexOf(stop))
    }

    function setGradient(stops, angle) {
        if (!enabled || !Array.isArray(stops) || stops.length < 2 || !Number.isFinite(angle))
            return false
        const sorted = []
        for (const stop of stops) {
            if (!stop || !Number.isFinite(stop.position) || stop.position < 0 || stop.position > 1
                || !colorPanel.parseColor(stop.color))
                return false
            sorted.push({position: stop.position, color: String(stop.color)})
        }
        sorted.sort(function(a, b) { return a.position - b.position })
        gradientStops = sorted
        gradientAngle = (angle % 360 + 360) % 360
        selectStop(Math.min(currentStop, sorted.length - 1))
        gradientEdited(gradientStops, gradientAngle)
        return true
    }

    implicitWidth: 48
    Accessible.name: EControlConfig.textFor(control, "SelectColor1", ELocale.texts).arg(value)
    contentItem: ERectangle {
        radius: 2
        border.width: 1
        opacity: control.enabled ? 1 : 0.4
        border.color: EPaletteManager.ThemePalette.borderDefault(ETheme.dark)
        color: control.gradientEnabled ? "transparent" : colorPanel.parseColor(control.value) || "transparent"

        Canvas {
            id: preview

            readonly property var inputs: [control.gradientStops, control.gradientAngle, width, height]

            anchors.margins: 1
            anchors.fill: parent
            visible: control.gradientEnabled

            onInputsChanged: requestPaint()
            onVisibleChanged: requestPaint()
            onPaint: {
                if (!visible || !available || !width || !height)
                    return
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                if (!Array.isArray(control.gradientStops) || !isFinite(control.gradientAngle))
                    return
                const angle = control.gradientAngle * Math.PI / 180
                const x = Math.cos(angle)
                const y = Math.sin(angle)
                const span = (Math.abs(x) * width + Math.abs(y) * height) / 2
                const ramp = ctx.createLinearGradient(width / 2 - span * x, height / 2 - span * y,
                    width / 2 + span * x, height / 2 + span * y)
                for (const stop of control.gradientStops) {
                    if (stop && Number.isFinite(stop.position) && stop.position >= 0 && stop.position <= 1)
                        ramp.addColorStop(stop.position, colorPanel.parseColor(stop.color) || "transparent")
                }
                ctx.fillStyle = ramp
                ctx.fillRect(0, 0, width, height)
            }
        }
    }

    onClicked: show()
    onEnabledChanged: if (!enabled)
        colorPopup.close()
    onValueChanged: if (colorPanel && !gradientEnabled && !colorPopup.formatting)
        colorPanel.value = value
    onGradientEnabledChanged: {
        if (colorPopup && colorPanel) {
            colorPopup.close()
            colorPanel.value = gradientEnabled && stopAt(currentStop) ? stopAt(currentStop).color : value
        }
    }

    PickerPopup {
        id: colorPopup

        property int selectedStop: 0
        property real originalAngle: 0
        property var originalStops: []
        property bool formatting: false
        property string previousFormat: ""
        property bool editingGradient: false

        function rollback() {
            if (!editingGradient)
                return
            editingGradient = false
            control.gradientStops = originalStops
            control.gradientAngle = originalAngle
            control.selectStop(0)
        }

        padding: 0
        contentItem: FormControls.EColorPickerPanel {
            id: colorPanel

            value: control.value
            predefine: control.predefine
            showAlpha: control.showAlpha
            colorFormat: control.colorFormat
            showButtons: control.showButtons
            valueOnClear: control.valueOnClear
            commitOnConfirm: control.commitOnConfirm
            clearable: control.clearable && !control.gradientEnabled
            headerDelegate: control.gradientEnabled ? gradientEditor : null

            onCleared: {
                control.cleared()
                colorPopup.close()
            }
            Component.onCompleted: colorPopup.previousFormat = colorFormat
            onCanceled: {
                colorPopup.rollback()
                control.canceled()
                colorPopup.close()
            }
            onPicked: function(value) {
                if (control.gradientEnabled)
                    return
                control.value = colorPanel.value
                control.picked(value)
                control.changed(control.value)
            }
            onConfirmed: function(value) {
                if (control.gradientEnabled) {
                    colorPopup.editingGradient = false
                    control.gradientConfirmed(control.gradientStops, control.gradientAngle)
                } else {
                    control.confirmed(value)
                }
                colorPopup.close()
            }
            onActiveChanged: function(value) {
                if (!control.gradientEnabled)
                    control.activeChanged(value)
                else if (colorPopup.editingGradient && control.stopAt(control.currentStop))
                    control.setStop(control.currentStop, control.stopAt(control.currentStop).position, value)
            }
            onColorFormatChanged: {
                if (control.gradientEnabled || !colorPopup.previousFormat)
                    return
                const current = parseColor(control.value, colorPopup.previousFormat)
                colorPopup.previousFormat = colorFormat
                if (current) {
                    colorPopup.formatting = true
                    control.value = formattedColor(current)
                    colorPopup.formatting = false
                }
            }
        }

        onClosed: {
            rollback()
            colorPanel.cancel()
        }
        onVisibleChanged: control.popupVisibleChanged(visible)
        onOpened: {
            if (control.gradientEnabled) {
                originalStops = control.gradientStops
                originalAngle = control.gradientAngle
                editingGradient = true
                control.selectStop(0)
            }
            colorPanel.begin(control.gradientEnabled ? colorPanel.value : control.value)
        }
    }
    Component {
        id: gradientEditor

        Column {
            spacing: 8

            Flow {
                spacing: 6
                width: parent.width

                Repeater {
                    model: Array.isArray(control.gradientStops) ? control.gradientStops : []

                    Rectangle {
                        radius: 4
                        width: 26
                        height: 26
                        border.width: index === control.currentStop ? 3 : 1
                        border.color: EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
                        color: modelData && colorPanel.parseColor(modelData.color) || "transparent"

                        MouseArea {
                            anchors.fill: parent

                            onClicked: control.selectStop(index)
                        }
                    }
                }
            }
            Row {
                spacing: 6

                ESpinBox {
                    from: 0
                    to: 100
                    width: 96
                    suffix: "%"
                    size: EStyle.Small
                    Accessible.name: ELocale.texts.StopPosition
                    value: control.stopAt(control.currentStop)
                        ? Math.round(control.stopAt(control.currentStop).position * 100) : 0

                    onValueModified: control.setStop(control.currentStop, value / 100, colorPanel.value)
                }
                ESpinBox {
                    from: 0
                    to: 359
                    width: 96
                    suffix: "°"
                    size: EStyle.Small
                    value: Math.round(control.gradientAngle)
                    Accessible.name: ELocale.texts.GradientAngle

                    onValueModified: control.setGradient(control.gradientStops, value)
                }
                EButton {
                    text: "+"
                    size: EStyle.Small
                    Accessible.name: ELocale.texts.AddStop
                    enabled: Array.isArray(control.gradientStops)

                    onClicked: control.setStop(control.gradientStops.length, 0.5, colorPanel.value)
                }
                EButton {
                    text: "−"
                    size: EStyle.Small
                    Accessible.name: ELocale.texts.RemoveStop
                    enabled: Array.isArray(control.gradientStops) && control.gradientStops.length > 2

                    onClicked: control.removeStop(control.currentStop)
                }
            }
        }
    }
}
