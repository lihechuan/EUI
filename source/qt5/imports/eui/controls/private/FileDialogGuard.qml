import EUI.Private 1.0
import QtQuick 2.15

Timer {
    id: guard

    property var dialog
    property bool queued: false
    property bool closing: false
    property bool retired: false

    readonly property PickerFileUtils files: PickerFileUtils {}
    readonly property bool nativeWindows: Qt.platform.pluginName === "windows"
    readonly property Timer opening: Timer {
        interval: guard.nativeWindows ? 1000 : 1

        onTriggered: guard.ready()
    }

    function ready() {
        opening.stop()
        if (closing)
            close()
    }

    function show() {
        queued = false
        opening.start()
        dialog.open()
    }

    function open() {
        if (retired)
            return
        closing = false
        if (dialog.visible)
            return
        if (Qt.platform.os !== "windows") {
            show()
            return
        }
        queued = true
        if (!running) {
            interval = 1
            start()
        }
    }

    function close() {
        if (retired)
            return
        queued = false
        if (opening.running && dialog.visible) {
            closing = true
            return
        }
        closing = false
        if (nativeWindows && dialog.visible) {
            interval = 500
            restart()
        }
        dialog.close()
    }

    function dispose() {
        if (retired)
            return
        retired = true
        const releasing = nativeWindows && (dialog.visible || running)
        stop()
        opening.stop()
        if (releasing) {
            files.releaseDialog(dialog)
        } else {
            dialog.close()
            dialog.destroy()
        }
    }

    onTriggered: if (queued)
        show()
    Component.onCompleted: if (nativeWindows && typeof dialog.currentFolderChanged === "function")
        dialog.currentFolderChanged.connect(function() {
            if (opening.running && dialog.visible)
                Qt.callLater(guard.ready)
        })
}
