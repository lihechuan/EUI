import EUI 1.0
import QtQuick 2.15

EProgress {
    id: control

    readonly property alias failed: state.failed
    readonly property alias pendingCount: state.pending

    function fail() {
        return finish(false)
    }

    function reset() {
        hideDelay.stop()
        state.pending = 0
        state.shown = false
        state.failed = false
        value = 0
    }

    function start() {
        hideDelay.stop()
        if (!state.pending) {
            state.failed = false
            value = 0
        }
        state.pending++
        state.shown = true
    }

    function finish(success) {
        if (state.pending < 1)
            return false
        if (success === false)
            state.failed = true
        if (!--state.pending) {
            value = 1
            hideDelay.restart()
        }
        return true
    }

    strokeWidth: 3
    visible: state.shown
    indeterminate: pendingCount > 0 && value <= 0
    status: failed ? "exception" : pendingCount ? "" : "success"

    QtObject {
        id: state

        property int pending: 0
        property bool shown: false
        property bool failed: false
    }
    Timer {
        id: hideDelay

        interval: 450

        onTriggered: state.shown = false
    }
}
