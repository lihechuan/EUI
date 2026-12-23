import EUI 1.0
import QtQuick 2.15
import QtTest 1.2
import QtQuick.Window 2.15

TestCase {
    id: testCase

    readonly property url target: Qt.resolvedUrl("preview%231.csv")

    function test_cancelOnBusy_data() {
        return [{tag: "native", custom: false}, {tag: "custom", custom: true}]
    }

    function test_addDuringAbort_data() {
        return [{tag: "abort", remove: false}, {tag: "remove", remove: true}]
    }

    function test_fileUrl_data() {
        return [{tag: "query", suffix: "?version=2"}, {tag: "fragment", suffix: "#copy"}]
    }

    function test_asyncBusy_data() {
        return [{tag: "beforeUpload", kind: "beforeUpload"}, {tag: "data", kind: "data"}]
    }

    function test_removePendingUpload_data() {
        return [{tag: "validation", from: "beforeUpload"}, {tag: "data", from: "data"},
            {tag: "status", from: "changed"}, {tag: "list", from: "fileListChanged"}]
    }

    function test_removeDuringAbort() {
        const item = createTemporaryObject(uploadComponent, testCase)
        item.fileList = [{url: "file:///first.csv", status: "ready"},
            {url: "file:///later.csv", status: "ready"}]
        item.httpRequest = function() {
            return {abort: function() { item.removeFile(1) }}
        }
        verify(item.submit())
        verify(item.removeFile(0))
        compare(item.fileList.length, 0)
        verify(!item.uploading)
    }

    function test_disposeOpenUpload() {
        const upload = createTemporaryObject(uploadComponent, testCase)
        upload.open()
        const dialog = findChild(upload, "uploadFileDialog")
        verify(dialog !== null)
        tryCompare(dialog, "visible", true)
        upload.destroy()
        tryVerify(function() { return !dialog || !dialog.visible })
        if (Qt.platform.pluginName === "windows")
            tryCompare(testCase.Window.window, "active", true)
    }

    function test_clearOnChangedSuccess() {
        const item = createTemporaryObject(uploadComponent, testCase)
        item.fileList = [{url: "file:///1.txt", status: "ready"}]
        let cleared = false
        item.changed.connect(function(file) {
            if (file.status === "success")
                cleared = item.clearFiles(["success"])
        })
        item.httpRequest = function(request) { request.onSuccess("saved") }
        verify(item.submit())
        verify(cleared)
        compare(item.fileList.length, 0)
    }

    function test_cancelOnChange() {
        const upload = createTemporaryObject(uploadComponent, testCase)
        let requests = 0
        upload.httpRequest = function(request) { ++requests }
        upload.changed.connect(function(file) {
            if (file.status === "uploading")
                upload.cancel()
        })
        verify(upload.addFiles([Qt.resolvedUrl("tst_file_operations.qml")]))
        upload.submit()
        compare(requests, 0)
        verify(!upload.uploading)
        compare(upload.fileList[0].status, "ready")
    }

    function test_closeOnPopupVisible() {
        const picker = createTemporaryObject(pickerComponent, testCase, {value: "original"})
        let opened = false
        picker.popupVisibleChanged.connect(function() {
            if (picker.popupVisible) {
                opened = true
                picker.close()
            }
        })
        verify(picker.open())
        tryVerify(function() { return opened && !picker.popupVisible })
        if (Qt.platform.pluginName === "windows")
            tryCompare(testCase.Window.window, "active", true)
        compare(picker.value, "original")
    }

    function test_cancelNativeOnChange() {
        const item = createTemporaryObject(uploadComponent, testCase)
        const failures = []
        item.failed.connect(function(file, message) { failures.push(message) })
        item.changed.connect(function(file) {
            if (file.status === "uploading")
                item.cancel()
        })
        verify(item.addFiles([Qt.resolvedUrl("tst_file_operations.qml")]))
        verify(!item.submit())
        compare(failures.length, 0)
        verify(!item.uploading)
        compare(item.fileList[0].status, "ready")
    }

    function test_cancelOnBusy(data) {
        const item = createTemporaryObject(uploadComponent, testCase)
        let calls = 0
        let errors = 0
        if (data.custom)
            item.httpRequest = function() { ++calls }
        item.failed.connect(function() { ++errors })
        item.uploadingChanged.connect(function() {
            if (item.uploading)
                item.cancel()
        })
        verify(item.addFiles([Qt.resolvedUrl("tst_file_operations.qml")]))
        item.submit()
        compare(calls, 0)
        compare(errors, 0)
        verify(!item.uploading)
        compare(item.fileList[0].status, "ready")
    }

    function test_retryOnChangedError() {
        const item = createTemporaryObject(uploadComponent, testCase)
        item.fileList = [{url: "file:///1.txt", status: "ready"}]
        let calls = 0
        item.changed.connect(function(file) {
            if (file.status === "error" && calls === 1)
                item.submit()
        })
        item.httpRequest = function(request) {
            ++calls
            if (calls === 1)
                request.onError("retry")
            else
                request.onSuccess("saved")
        }
        verify(item.submit())
        compare(calls, 2)
        compare(item.fileList[0].status, "success")
        compare(item.lastError, "")
    }

    function test_cancelPendingDialogs() {
        const upload = createTemporaryObject(uploadComponent, testCase)
        const picker = createTemporaryObject(pickerComponent, testCase, {value: "original"})
        upload.open()
        upload.enabled = false
        upload.enabled = true
        verify(picker.open())
        picker.close()
        verify(picker.open())
        picker.mode = "folder"
        wait(60)
        compare(picker.dialog, null)
        verify(!picker.popupVisible)
        compare(picker.value, "original")
        verify(!findChild(upload, "uploadFileDialog").visible)
        compare(upload.fileList.length, 0)
    }

    function test_removeOnFileListChange() {
        const item = createTemporaryObject(uploadComponent, testCase)
        item.fileList = [{url: "file:///test.csv", status: "ready"}]
        let calls = 0
        item.fileListChanged.connect(function() {
            if (item.fileList.length && item.fileList[0].status === "uploading")
                item.removeFile(0)
        })
        const seen = []
        item.changed.connect(function(file) { seen.push(file.status) })
        item.httpRequest = function(options) { ++calls }
        item.submit()
        verify(!item.uploading)
        compare(calls, 0)
        compare(item.fileList.length, 0)
        verify(seen.indexOf("uploading") === -1)
    }

    function test_retry() {
        const upload = createTemporaryObject(uploadComponent, testCase)
        const results = []
        upload.succeeded.connect(function(url, response) {
            results.push([String(url), response])
        })
        const url = Qt.resolvedUrl("tst_file_operations.qml")
        verify(upload.addFiles([url]))
        verify(!upload.submit())
        compare(upload.fileList[0].status, "error")
        upload.httpRequest = function(request) {
            compare(Object.keys(request.data).length, 0)
            request.onSuccess(0)
        }
        verify(upload.submit())
        compare(results, [[String(url), "0"]])
        compare(upload.fileList[0].response, 0)
        compare(upload.lastError, "")
    }

    function test_queue() {
        const upload = createTemporaryObject(uploadComponent, testCase, {autoUpload: true})
        const requests = []
        upload.beforeUpload = function(file) { return file.name === "preview#1.csv" }
        upload.httpRequest = function(request) { requests.push(request) }
        verify(ETableIO.writeText(target, "original").ok)
        verify(upload.addFiles([Qt.resolvedUrl("tst_file_operations.qml"), target]))
        tryCompare(requests, "length", 1)
        compare(requests[0].file.name, "preview#1.csv")
        requests[0].onSuccess("ok")
        compare(upload.fileList[0].status, "ready")
        compare(upload.fileList[1].status, "success")
    }

    function test_replaceActiveUrl() {
        const item = createTemporaryObject(uploadComponent, testCase)
        item.fileList = [{uid: 1, url: "file:///first.csv", status: "ready"}]
        let send
        const requests = []
        item.data = function() {
            return {then: function(resolve) { send = resolve }}
        }
        item.httpRequest = function(options) {
            requests.push(options.file.url)
            options.onSuccess("ok")
        }
        verify(item.submit())
        item.fileList = [{uid: 1, url: "file:///other.csv", status: "ready"}]
        send({})
        compare(requests, [])
        verify(!item.uploading)
        compare(item.fileList[0].status, "ready")
        item.data = ({})
        verify(item.submit())
        compare(requests, ["file:///other.csv"])
    }

    function test_asyncBusy(data) {
        const item = createTemporaryObject(uploadComponent, testCase)
        let calls = 0
        const states = []
        item.uploadingChanged.connect(function() {
            states.push(item.uploading)
        })
        let resolve
        item[data.kind] = function() {
            return {
                then: function(done) {
                    resolve = done
                }
            }
        }
        item.httpRequest = function(request) { ++calls }
        verify(item.addFiles([Qt.resolvedUrl("tst_file_operations.qml")]))
        verify(item.submit())
        verify(item.uploading)
        resolve(data.kind === "beforeUpload" ? true : {})
        compare(calls, 1)
        compare(states, [true])
        item.cancel()
        compare(states, [true, false])
        verify(!item.uploading)
        compare(item.fileList[0].status, "ready")
    }

    function test_reopenDuringClose() {
        const picker = createTemporaryObject(pickerComponent, testCase, {value: "original"})
        let reopened = false
        picker.popupVisibleChanged.connect(function() {
            if (picker.popupVisible && !reopened) {
                reopened = true
                picker.close()
                verify(picker.open())
            }
        })
        verify(picker.open())
        tryVerify(function() { return reopened && !picker.dialog.guard.opening.running })
        verify(picker.popupVisible)
        picker.close()
        verify(picker.open())
        picker.mode = "folder"
        tryVerify(function() { return !picker.popupVisible })
        compare(picker.value, "original")
        if (Qt.platform.pluginName === "windows")
            tryCompare(testCase.Window.window, "active", true)
    }

    function test_addDuringAbort(data) {
        const item = createTemporaryObject(uploadComponent, testCase, {autoUpload: true})
        item.fileList = [{url: "file:///first.csv", status: "ready"}]
        let calls = 0
        const next = Qt.resolvedUrl("tst_file_operations.qml")
        item.httpRequest = function(options) {
            if (++calls === 1)
                return {abort: function() { item.addFiles([next]) }}
            options.onSuccess("saved")
        }
        verify(item.submit())
        verify(data.remove ? item.removeFile(0) : item.abort(item.fileList[0]))
        compare(item.fileList.length, data.remove ? 1 : 2)
        tryVerify(function() { return calls === 2 })
        compare(item.fileList[item.fileList.length - 1].status, "success")
        verify(!item.uploading)
    }

    function test_removeActiveUpload() {
        const item = createTemporaryObject(uploadComponent, testCase)
        let cancelled = 0
        let first
        item.fileList = [{uid: 1, url: "file:///first.csv", status: "ready"},
            {uid: 2, url: "file:///later.csv", status: "ready"}]
        item.httpRequest = function(options) {
            if (options.file.uid === 1) {
                first = options
                return {abort: function() { ++cancelled }}
            }
            options.onSuccess("saved")
        }
        verify(item.submit())
        item.fileList = item.fileList.slice(1)
        compare(cancelled, 1)
        first.onError("stale")
        tryVerify(function() { return item.fileList[0].status === "success" })
        compare(item.lastError, "")
        compare(item.fileList[0].response, "saved")
        verify(!item.uploading)
    }

    function test_removePendingUpload(data) {
        const item = createTemporaryObject(uploadComponent, testCase)
        item.fileList = [{uid: 1, url: "file:///first.csv", status: "ready"},
            {uid: 2, url: "file:///later.csv", status: "ready"}]
        const requests = []
        let resume
        if (data.from === "changed" || data.from === "fileListChanged") {
            item[data.from].connect(function() {
                if (item.fileList.length > 1 && item.fileList[0].status === "uploading")
                    item.fileList = item.fileList.slice(1)
            })
        } else {
            item[data.from] = function(file) {
                if (file.uid === 1)
                    return {then: function(resolve) { resume = resolve }}
                return data.from === "beforeUpload" ? true : {}
            }
        }
        item.httpRequest = function(options) {
            requests.push(options.file.uid)
            options.onSuccess("ok")
        }
        item.submit()
        if (resume) {
            item.fileList = item.fileList.slice(1)
            resume(data.from === "beforeUpload" ? true : {})
        }
        tryVerify(function() { return item.fileList[0].status === "success" })
        compare(requests, [2])
        verify(!item.uploading)
    }

    function test_fileUrl(data) {
        const table = createTemporaryObject(tableComponent, testCase)
        const image = createTemporaryObject(imageComponent, testCase)
        const upload = createTemporaryObject(uploadComponent, testCase)
        const invalid = String(target) + data.suffix
        const errors = []
        table.operationFailed.connect(function(action, message) {
            if (message)
                errors.push(action)
        })
        const contents = "name\r\nOriginal"
        verify(ETableIO.writeText(target, contents).ok)
        verify(!upload.addFiles([invalid]))
        verify(!upload.addDirectories([String(Qt.resolvedUrl("./")) + data.suffix]))
        verify(!image.downloadPreview(invalid))
        verify(!table.printData(invalid))
        verify(!table.exportData(invalid, {type: "csv"}))
        verify(!table.exportData(invalid, {type: "xlsx"}))
        let imported
        table.importData(invalid, {type: "csv"}).then(function(ok) { imported = ok })
        tryCompare(errors, "length", 4)
        tryVerify(function() { return imported !== undefined })
        compare(imported, false)
        compare(table.model[0].name, "Current")
        compare(ETableIO.readText(target).text, contents)
        verify(image.downloadPreview(target))
        compare(ETableIO.readText(target).text, "replacement")
    }

    when: windowShown

    Component {
        id: pickerComponent

        EFilePicker {}
    }
    Component {
        id: uploadComponent

        EUpload {
            multiple: true
        }
    }
    Component {
        id: tableComponent

        ETable {
            columns: [{prop: "name"}]
            model: [{name: "Current"}]
        }
    }
    Component {
        id: imageComponent

        EImage {
            previewSrcList: ["data:,replacement"]
        }
    }
}
