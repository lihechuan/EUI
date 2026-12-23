import EUI 1.0
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property var value: 0
    property int precision: 0
    property string title: ""
    property int duration: 600
    property string prefix: ""
    property string suffix: ""
    property real startValue: 0
    property var formatter: null
    property bool animated: false
    property bool countdown: false
    property string format: "HH:mm:ss"
    property Component titleDelegate: null
    property Component prefixDelegate: null
    property Component suffixDelegate: null
    property string groupSeparator: EControlConfig.textFor(control, "NumberGroupSeparator", ELocale.texts)
    property string decimalSeparator: EControlConfig.textFor(control, "NumberDecimalSeparator", ELocale.texts)

    readonly property bool animating: counter.running
    readonly property string displayValue: formatValue()
    readonly property real remaining: Math.max(0, Number(value) - internal.now)
    readonly property var displayNumber: animated && !countdown && duration > 0 && isFinite(Number(value))
        ? internal.current : value

    signal finished()
    signal changed(real remaining)

    function tick() {
        internal.now = Date.now()
        changed(remaining)
        if (remaining === 0 && !internal.finished) {
            internal.finished = true
            finished()
        }
    }

    function restartAnimation() {
        counter.stop()
        if (!animated || countdown || duration <= 0 || !isFinite(startValue) || !isFinite(Number(value))) {
            internal.current = isFinite(Number(value)) ? Number(value) : 0
            return false
        }
        counter.from = startValue
        counter.to = Number(value)
        counter.duration = duration
        counter.start()
        return true
    }

    function formatValue() {
        if (typeof formatter === "function")
            return String(formatter(countdown ? remaining : displayNumber))
        if (countdown)
            return formatCountdown()
        return isFinite(Number(value))
            ? EDataUtils.formatNumber(displayNumber, precision, groupSeparator, decimalSeparator)
            : EControlConfig.textFor(control, "MissingValue", ELocale.texts)
    }

    function formatCountdown() {
        const tokens = format.replace(/\[[^\]]*\]/g, "")
        const hasDays = /D/.test(tokens)
        const hasHours = /H/.test(tokens)
        const hasMinutes = /m/.test(tokens)
        const units = {
            D: Math.floor(remaining / 86400000),
            H: Math.floor(remaining / 3600000) % (hasDays ? 24 : 1000000000),
            m: Math.floor(remaining / 60000) % (hasHours || hasDays ? 60 : 1000000000),
            s: Math.floor(remaining / 1000) % (hasMinutes || hasHours || hasDays ? 60 : 1000000000),
            S: Math.floor(remaining % 1000)
        }
        return format.replace(/\[([^\]]*)\]|D{1,2}|H{1,2}|m{1,2}|s{1,2}|S{1,3}/g, function(token, literal) {
            if (literal !== undefined)
                return literal
            let text = String(token[0] === "S" ? Math.floor(units.S / Math.pow(10, 3 - token.length))
                : units[token[0]])
            while (text.length < token.length)
                text = "0" + text
            return text
        })
    }

    implicitWidth: statisticColumn.implicitWidth
    implicitHeight: statisticColumn.implicitHeight
    contentItem: Column {
        id: statisticColumn

        spacing: 8

        EText {
            font.pixelSize: 14
            text: control.title
            visible: text.length > 0 && !titleSlot.active
            color: EPaletteManager.ThemePalette.textRegular(ETheme.dark)
        }
        Loader {
            id: titleSlot

            visible: active
            active: control.titleDelegate !== null
            sourceComponent: control.titleDelegate
        }
        Row {
            spacing: 4

            Loader {
                visible: active
                active: control.prefixDelegate !== null
                sourceComponent: control.prefixDelegate
            }
            EText {
                font.pixelSize: 28
                objectName: "statisticValue"
                color: EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
                text: (control.prefixDelegate ? "" : control.prefix) + control.displayValue
                    + (control.suffixDelegate ? "" : control.suffix)
            }
            Loader {
                visible: active
                active: control.suffixDelegate !== null
                sourceComponent: control.suffixDelegate
            }
        }
    }

    onAnimatedChanged: if (internal && internal.ready)
        restartAnimation()
    onDurationChanged: if (internal && internal.ready)
        restartAnimation()
    onCountdownChanged: if (internal && internal.ready)
        restartAnimation()
    Component.onCompleted: {
        internal.ready = true
        restartAnimation()
        if (countdown)
            tick()
    }
    onValueChanged: {
        if (!internal)
            return
        if (internal.ready)
            restartAnimation()
        internal.finished = false
        internal.now = Date.now()
        if (countdown)
            Qt.callLater(tick)
    }

    QtObject {
        id: internal

        property real current: 0
        property bool ready: false
        property bool finished: false
        property real now: Date.now()
    }
    NumberAnimation {
        id: counter

        target: internal
        property: "current"
        easing.type: Easing.OutCubic
    }
    Timer {
        repeat: true
        running: control.countdown && control.visible && control.enabled && !internal.finished
        interval: /S{2,3}/.test(control.format.replace(/\[[^\]]*\]/g, "")) ? 30
            : /S/.test(control.format.replace(/\[[^\]]*\]/g, "")) ? 100 : 250

        onTriggered: control.tick()
    }
}
