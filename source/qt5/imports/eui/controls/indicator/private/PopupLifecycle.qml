import QtQuick 2.15
import QtQml 2.15
import QtQuick.Window 2.15

Connections {
    id: lifecycle

    property int generation: 0
    property bool loaded: false
    property bool pending: false
    property Item previousFocus: null

    readonly property var hostWindow: target && target.parent ? target.parent.Window.window : null
    readonly property Timer closeTimer: Timer {
        interval: Math.max(0, lifecycle.target.closeDelay)

        onTriggered: lifecycle.target.visible = false
    }
    readonly property Timer openTimer: Timer {
        interval: Math.max(0, lifecycle.target.openDelay)

        onTriggered: if (lifecycle.target.enabled)
            lifecycle.target.visible = true
    }

    function onClosed() {
        target.closeAutoFocused()
    }

    function onOpened() {
        if (target.autofocus)
            target.forceActiveFocus()
        target.openAutoFocused()
    }

    function onAboutToShow() {
        ++generation
        pending = false
        loaded = true
        previousFocus = hostWindow ? hostWindow.activeFocusItem : null
    }

    function open() {
        if (!target.enabled)
            return false
        closeTimer.stop()
        if (pending) {
            ++generation
            pending = false
        }
        if (target.openDelay > 0)
            openTimer.restart()
        else
            target.visible = true
        return true
    }

    function onVisibleChanged() {
        if (target.visible)
            return
        closeTimer.stop()
        ++generation
        pending = false
        if (target.destroyOnClose)
            loaded = false
        if (previousFocus && previousFocus.enabled && previousFocus.visible)
            previousFocus.forceActiveFocus()
    }

    function requestClose() {
        openTimer.stop()
        if (!target.visible || pending)
            return false
        const revision = generation
        pending = true
        let completed = false
        function finish(cancel, rejected) {
            if (completed || !lifecycle || revision !== generation)
                return
            completed = true
            if (cancel === true) {
                pending = false
                if (rejected)
                    target.closeRejected()
            } else if (target.closeDelay > 0)
                closeTimer.restart()
            else
                target.visible = false
        }

        function reject() {
            finish(true, true)
        }

        try {
            const result = typeof target.beforeClose === "function"
                ? target.beforeClose(function(cancel) { finish(cancel) }) : true
            if (result && typeof result.then === "function")
                result.then(function(allowed) { finish(allowed === false, true) }, reject)
            else if (!completed && result === false) {
                reject()
                return false
            } else if (result === true)
                finish()
        } catch (error) {
            if (completed)
                return true
            reject()
            return false
        }
        return true
    }
}
