import EUI 1.0
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Controls 2.15

Switch {
    id: control

    property var value
    property int activeIcon
    property int inactiveIcon
    property int duration: 300
    property bool loading: false
    property string activeText: ""
    property var activeValue: true
    property var beforeChange: null
    property string inactiveText: ""
    property var inactiveValue: false
    property bool validateEvent: true
    property string accessibleName: text
    property int size: EControlConfig.sizeFor(control)
    property color activeColor: EPaletteManager.ThemePalette.fetchColorForStyle()
    property color inactiveColor: EPaletteManager.StatePalette.resolveSwitchOffColor(
        EPaletteManager.createStateObject(this, EStyle.Color)
            .setDark(ETheme.dark)
    )

    signal changeRejected(string message)

    function requestChange(nextChecked, previousChecked) {
        if (!enabled || loading)
            return false
        const revision = ++guardState.revision
        const previous = previousChecked === undefined ? checked : Boolean(previousChecked)

        function reject(error) {
            return finish(false, String(error))
        }

        function finish(allowed, message) {
            if (!control || revision !== guardState.revision || !guardState.invalidate())
                return false
            const accepted = control.enabled && allowed !== false
            const target = accepted ? Boolean(nextChecked) : previous
            if (control.checked !== target)
                control.toggle()
            if (accepted)
                guardState.syncValue()
            if (message !== undefined)
                control.changeRejected(message)
            return accepted
        }

        try {
            const guard = beforeChange
            const result = typeof guard === "function" ? guard() : true
            if (!control || revision !== guardState.revision)
                return false
            if (guard !== beforeChange || !enabled)
                return finish(false)
            if (result && typeof result.then === "function") {
                if (checked !== previous)
                    toggle()
                guardState.pending = true
                EValueUtils.setSwitchLoading(control, true)
                result.then(function(allowed) {
                    return finish(allowed)
                }, reject)
                return true
            }
            return finish(result)
        } catch (error) {
            return reject(error)
        }
    }

    padding: 0
    spacing: 8
    width: implicitWidth
    height: implicitHeight
    Accessible.checked: control.checked
    Accessible.role: Accessible.CheckBox
    Accessible.name: control.accessibleName
    text: checked ? activeText : inactiveText
    font.pixelSize: EDefaultConfig.controlFontPixelSize(control.size)
    implicitWidth: (control.text.length > 0 ? implicitContentWidth : inside.minWidth)
        + leftPadding + rightPadding
    implicitHeight: Math.max(EDefaultConfig.switchHeight(control.size),
        control.text.length > 0 ? implicitContentHeight + topPadding + bottomPadding : 0)
    contentItem: EText {
        font: control.font
        text: control.text
        elide: Text.ElideRight
        objectName: "switchLabel"
        verticalAlignment: Text.AlignVCenter
        leftPadding: control.indicator && !control.mirrored
            ? control.indicator.width + control.spacing : 0
        rightPadding: control.indicator && control.mirrored
            ? control.indicator.width + control.spacing : 0
        color: EPaletteManager.StatePalette.defaultTextColor(
            EPaletteManager.createStateObject(this, EStyle.TextColor)
                .setDark(ETheme.dark)
                .setEnabled(control.enabled)
        )
    }
    indicator: ERectangle {
        clip: true
        radius: height
        width: inside.baseWidth
        objectName: "switchTrack"
        height: inside.trackHeight
        y: control.topPadding + (control.availableHeight - height) / 2
        x: control.mirrored ? control.width - width - control.rightPadding : control.leftPadding
        color: EPaletteManager.StatePalette.computeBackgroundColor(
            EPaletteManager.createStateObject(this, EStyle.Color)
                .setDark(ETheme.dark)
                .setEnabled(control.enabled)
                .setColor(inside.color)
                .setComponentStyle(EStyle.Default)
        )

        Behavior on color {
            ColorAnimation {
                easing.type: Easing.Bezier
                duration: Math.max(0, control.duration)
                easing.bezierCurve: [0.645, 0.045, 0.355, 1, 1, 1]
            }
        }
        ERectangle {
            y: 2
            height: width
            radius: height / 2
            objectName: "switchThumb"
            width: Math.max(0, inside.trackHeight - 4)
            x: 2 + control.visualPosition * Math.max(0, parent.width - width - 4)
            color: EPaletteManager.DefaultPalette.resolveThemeBackgroundColor(false)

            ELoading {
                height: width
                width: parent.width - 4
                anchors.centerIn: parent
                visible: control.loading
            }
            EIcon {
                color: inside.color
                anchors.fill: parent
                iconSource: inside.icon
                visible: !control.loading
                iconSize: parent.width - 4

                Behavior on color {
                    ColorAnimation {
                        easing.type: Easing.Bezier
                        duration: Math.max(0, control.duration)
                        easing.bezierCurve: [0.645, 0.045, 0.355, 1, 1, 1]
                    }
                }
            }
            Behavior on x {
                NumberAnimation {
                    easing.type: Easing.Bezier
                    duration: Math.max(0, control.duration)
                    easing.bezierCurve: [0.645, 0.045, 0.355, 1, 1, 1]
                }
            }
        }
    }

    onCanceled: guardState.pressRevision = null
    onReleased: guardState.pressRevision = null
    onActiveValueChanged: guardState.syncFromChecked()
    onInactiveValueChanged: guardState.syncFromChecked()
    onPressed: guardState.pressRevision = guardState.revision
    onBeforeChangeChanged: if (guardState.pending)
        guardState.invalidate()
    onLoadingChanged: if (!loading && guardState.pending)
        guardState.invalidate()
    onEnabledChanged: if (!enabled && loading)
        EValueUtils.setSwitchLoading(control, false)
    onCheckedChanged: if (pressed || guardState.pressRevision === null)
        guardState.syncFromChecked()
    Component.onCompleted: {
        if (value === undefined)
            guardState.syncValue()
        else if (checked !== (value === activeValue))
            toggle()
        guardState.ready = true
    }
    onToggled: {
        const pressedAt = guardState.pressRevision
        if (loading || (pressedAt !== null && pressedAt !== guardState.revision))
            toggle()
        else
            requestChange(checked, !checked)
    }
    onValueChanged: if (guardState.ready) {
        if (!guardState.invalidate() || value === undefined)
            return
        if (value !== (checked ? activeValue : inactiveValue) && checked !== (value === activeValue))
            toggle()
    }

    QtObject {
        id: inside

        property int minWidth: EDefaultConfig.switchHeight(control.size) * 2
        property int icon: control.checked ? control.activeIcon : control.inactiveIcon
        property color color: control.checked ? control.activeColor : control.inactiveColor
        property int baseWidth: control.text.length > 0 ? minWidth : Math.max(control.width, minWidth)
        property int trackHeight: Math.max(0, control.text.length > 0
            ? EDefaultConfig.switchHeight(control.size) : control.height)
    }
    QtObject {
        id: guardState

        property int revision: 0
        property bool ready: false
        property bool pending: false
        property var pressRevision: null

        function syncFromChecked() {
            if (ready && invalidate())
                syncValue()
        }

        function syncValue() {
            const next = control.checked ? control.activeValue : control.inactiveValue
            if (control.value !== next)
                EValueUtils.setControlValue(control, next)
        }

        function invalidate() {
            const current = ++revision
            if (pending) {
                pending = false
                if (control.loading)
                    EValueUtils.setSwitchLoading(control, false)
            }
            return current === revision
        }
    }
}
