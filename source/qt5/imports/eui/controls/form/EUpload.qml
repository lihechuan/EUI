import EUI 1.0
import EUI.Private 1.0
import "../private" as PrivateControls
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Dialogs 1.3
import QtQuick.Controls 2.15

Control {
    id: control
    default property alias content: uploadColumn.data

    property int limit: 0
    property var data: ({})
    property bool drag: false
    property var fileList: []
    property string accept: ""
    property string action: ""
    property var headers: ({})
    property int maxFileSize: 0
    property bool multiple: true
    property string lastError: ""
    property bool directory: false
    property var httpRequest: null
    property string method: "POST"
    property bool autoUpload: false
    property var beforeRemove: null
    property var beforeUpload: null
    property string listType: "text"
    property bool showFileList: true
    property string fieldName: "file"
    property int pictureCardSize: 144
    property Component tipDelegate: null
    property bool withCredentials: false
    property Component fileDelegate: null
    property alias name: control.fieldName
    property Component defaultDelegate: null
    property Component triggerDelegate: null
    property var nameFilters: [EControlConfig.textFor(control, "AllFiles", ELocale.texts)]

    readonly property alias uploading: internal.busy
    readonly property string effectiveLanguage: {
        const locale = EControlConfig.valueFor(control, "locale", ELocale.language)
        return typeof locale === "string" ? locale
            : locale && locale.name ? String(locale.name)
            : ELocale.language
    }

    signal removed(var file)
    signal previewed(var file)
    signal selected(var files)
    signal rejected(string message)
    signal changed(var file, var files)
    signal failed(var file, string message)
    signal exceeded(var files, var fileList)
    signal progress(var file, real percentage)
    signal succeeded(var file, string response)

    function cancel() {
        internal.cancelActive([])
    }

    function handleStart(file) {
        return addFiles([file])
    }

    function handleRemove(file) {
        const index = typeof file === "number" ? file : fileIndex(file)
        return removeFile(index)
    }

    function updateFile(file, status, error, extra) {
        return internal.notifyChange(internal.replaceFile(file, status, error, extra))
    }

    function open() {
        if (!enabled)
            return
        if (!internal.fileDialog)
            internal.fileDialog = fileDialogComponent.createObject(control)
        if (internal.fileDialog)
            internal.fileDialog.guard.open()
    }

    function clearFiles(statuses) {
        if (uploading)
            return false
        fileList = Array.isArray(statuses) ? fileList.filter(function(file) {
            return statuses.indexOf(file.status) < 0
        }) : []
        return true
    }

    function submit() {
        if (!enabled || uploading)
            return false
        internal.queue = fileList.filter(function(file) {
            return file.status === "ready" || file.status === "error"
        })
        return uploadNext()
    }

    function uploadNext() {
        while (enabled && !uploading && internal.queue.length) {
            const index = fileIndex(internal.queue.shift())
            if (index >= 0 && fileList[index].status !== "success")
                return upload(index)
        }
        return false
    }

    function fileIndex(file) {
        const isObject = file && typeof file === "object"
        const url = isObject && file.url !== undefined ? file.url : file
        return fileList.findIndex(function(item) {
            if (isObject && file.uid !== undefined)
                return item.uid === file.uid
            return url !== undefined && String(item.url) === String(url)
        })
    }

    function addDirectories(urls) {
        if (!enabled || !urls || typeof urls.length !== "number")
            return false
        const files = []
        for (let index = 0; index < urls.length; ++index) {
            const entries = uploader.directoryFiles(urls[index])
            for (let entry = 0; entry < entries.length; ++entry)
                files.push(entries[entry])
        }
        return addFiles(files)
    }

    function abort(file) {
        if (file === undefined) {
            cancel()
            return true
        }
        const index = fileIndex(file)
        if (index < 0)
            return false
        const pending = internal.queue.filter(function(item) {
            return control.fileIndex(item) !== index
        })
        if (internal.activeFile && fileIndex(internal.activeFile) === index)
            internal.cancelActive(pending)
        else
            internal.queue = pending
        return true
    }

    function updateProgress(file, percentage) {
        const amount = Number(percentage && typeof percentage === "object" ? percentage.percent : percentage)
        if (!isFinite(amount))
            return
        const percent = Math.max(0, Math.min(100, amount))
        const revision = internal.revision
        const current = updateFile(file, "uploading", "", {percentage: percent})
        if (current && revision === internal.revision)
            progress(current, percent)
    }

    function finishUpload(file, success, response, error) {
        const active = internal.activeFile || file
        const revision = internal.revision
        internal.request = null
        internal.activeFile = null
        lastError = error || ""
        const updated = internal.replaceFile(active, success ? "success" : "error", error, {
            response: response,
            percentage: success ? 100 : 0
        })
        if (revision === internal.revision)
            internal.busy = false
        internal.notifyChange(updated)
        if (success)
            succeeded(file.url || file, response === undefined || response === null ? "" : String(response))
        else
            failed(file.url || file, String(error || ""))
        if (internal.queue.length > 0)
            Qt.callLater(uploadNext)
    }

    function acceptsFile(name, mimeType) {
        if (!accept.trim())
            return true
        const lower = String(name).toLowerCase()
        return accept.split(",").some(function(type) {
            const token = type.trim().toLowerCase()
            if (token.charAt(0) === ".")
                return lower.slice(-token.length) === token
            if (mimeType && token === mimeType)
                return true
            if (mimeType && token.slice(-2) === "/*" && mimeType.indexOf(token.slice(0, -1)) === 0)
                return true
            if (token === "image/*")
                return /\.(png|jpg|jpeg|gif|webp|bmp|svg)$/.test(lower)
            if (token === "text/*")
                return /\.(txt|csv|json|xml|md|html|css|js)$/.test(lower)
            if (token.indexOf("/") < 0)
                return false
            const suffix = "." + token.split("/")[1]
            return lower.slice(-suffix.length) === suffix
        })
    }

    function removeFile(index) {
        if (!enabled || !Number.isInteger(index) || index < 0 || index >= fileList.length)
            return false
        const file = fileList[index]

        function remove(allowed) {
            if (allowed === false || !control.abort(file))
                return false
            const position = control.fileIndex(file)
            if (position < 0)
                return true
            const items = control.fileList.slice(0)
            items.splice(position, 1)
            control.fileList = items
            control.removed(file)
            return true
        }

        try {
            const result = typeof beforeRemove === "function" ? beforeRemove(file, fileList) : true
            if (result && typeof result.then === "function") {
                result.then(remove, function(error) {
                    control.lastError = String(error)
                })
                return true
            }
            return remove(result)
        } catch (error) {
            lastError = String(error)
            return false
        }
    }

    function startUpload(file) {
        const revision = internal.revision

        function send(fields) {
            if (revision !== internal.revision)
                return false
            if (!fields || typeof fields !== "object" || Array.isArray(fields)) {
                const message = effectiveLanguage.indexOf("zh") === 0
                    ? "上传数据必须是对象" : "Upload data must be an object"
                control.finishUpload(file, false, "", message)
                return false
            }
            return control.startRequest(file, fields)
        }

        try {
            const fields = typeof data === "function" ? data(file) : data
            if (revision !== internal.revision)
                return false
            if (fields && typeof fields.then === "function") {
                fields.then(send, function(error) {
                    if (revision !== internal.revision)
                        return
                    control.finishUpload(file, false, "", String(error))
                })
                return true
            }
            return send(fields)
        } catch (error) {
            if (revision === internal.revision)
                finishUpload(file, false, "", String(error))
            return false
        }
    }

    function startRequest(file, fields) {
        const revision = internal.revision
        lastError = ""
        if (revision === internal.revision)
            updateFile(file, "uploading", "", {percentage: 0})
        if (revision !== internal.revision)
            return internal.queue.length > 0
        if (typeof httpRequest !== "function") {
            internal.nativeRevision = revision
            return uploader.submit(file.url, action, fieldName, headers, fields, method, withCredentials)
        }

        let finished = false

        function fail(error) {
            finish(false, "", String(error))
        }

        function succeed(response) {
            finish(true, response, "")
        }

        function finish(success, response, error) {
            if (finished || revision !== internal.revision)
                return
            finished = true
            control.finishUpload(file, success, response, error)
        }

        try {
            const result = httpRequest({
                file: file,
                action: action,
                filename: fieldName,
                headers: headers,
                data: fields,
                method: method,
                withCredentials: withCredentials,
                onSuccess: succeed,
                onError: fail,
                onProgress: function(percentage) {
                    if (!finished && revision === internal.revision)
                        control.updateProgress(file, percentage)
                }
            })
            if (result && typeof result.then === "function")
                result.then(succeed, fail)
            if (!finished && result && typeof result.abort === "function") {
                if (revision === internal.revision)
                    internal.request = result
                else
                    result.abort()
            }
            return true
        } catch (error) {
            fail(error)
            return false
        }
    }

    function addFiles(urls) {
        if (!enabled || !urls || typeof urls.length !== "number")
            return false
        const items = fileList.slice(0)
        const added = []
        for (let index = 0; index < urls.length; ++index) {
            if (limit > 0 && items.length >= limit) {
                exceeded(urls, fileList)
                rejected(EControlConfig.textFor(control, "TheNumberOfFilesExceedsTheLimit", ELocale.texts))
                break
            }
            const entry = urls[index]
            const isObject = entry && typeof entry === "object"
            const url = String(isObject && entry.url !== undefined ? entry.url : entry)
            const info = uploader.fileInfo(url)
            if (!internal.acceptsInfo(info)) {
                rejected(EControlConfig.textFor(control, "TheFileIsUnreadableOrExceedsThe", ELocale.texts))
                continue
            }
            if (items.some(function(file) {
                return String(file.url) === url
            }))
                continue
            const file = {
                url: url,
                name: info.name,
                size: info.size,
                status: "ready",
                error: "",
                percentage: 0,
                uid: ++internal.nextUid,
                relativePath: isObject ? String(entry.relativePath || "") : ""
            }
            items.push(file)
            added.push(file)
            if (!multiple)
                break
        }
        fileList = items
        if (added.length) {
            selected(added)
            added.forEach(function(file) {
                internal.notifyChange(file)
            })
        }
        if (autoUpload && added.length) {
            for (const file of added) {
                const index = fileIndex(file)
                if (index >= 0 && fileList[index].status === "ready"
                    && internal.activeFile !== file && internal.queue.indexOf(file) < 0)
                    internal.queue.push(file)
            }
            uploadNext()
        }
        return added.length > 0
    }

    function upload(index) {
        if (!enabled || uploading || !Number.isInteger(index) || index < 0 || index >= fileList.length)
            return false
        const file = fileList[index]
        const revision = ++internal.revision
        internal.activeFile = file
        internal.busy = true
        if (revision !== internal.revision)
            return internal.queue.length > 0

        function skip(error) {
            if (revision !== internal.revision)
                return false
            if (error !== undefined)
                control.lastError = String(error)
            internal.activeFile = null
            internal.busy = false
            Qt.callLater(control.uploadNext)
            return false
        }

        function start(allowed) {
            if (revision !== internal.revision)
                return false
            if (allowed === false)
                return skip()
            let uploadFile = file
            if (allowed && typeof allowed === "object" && allowed.url !== undefined) {
                const url = String(allowed.url)
                const info = uploader.fileInfo(url)
                if (!internal.acceptsInfo(info)) {
                    control.finishUpload(
                        file,
                        false,
                        "",
                        EControlConfig.textFor(control, "TheFileIsUnreadableOrExceedsThe", ELocale.texts)
                    )
                    return false
                }
                uploadFile = Object.assign({}, file, {url: url, name: info.name, size: info.size})
                const position = control.fileIndex(file)
                if (position < 0)
                    return skip()
                const items = control.fileList.slice(0)
                items[position] = uploadFile
                internal.activeFile = uploadFile
                control.fileList = items
                if (revision !== internal.revision)
                    return false
            }
            return control.startUpload(uploadFile)
        }

        try {
            const result = typeof beforeUpload === "function" ? beforeUpload(file) : true
            if (revision !== internal.revision)
                return false
            if (result && typeof result.then === "function") {
                result.then(start, skip)
                return true
            }
            return start(result)
        } catch (error) {
            return skip(error)
        }
    }

    implicitWidth: 360
    implicitHeight: uploadColumn.implicitHeight
    contentItem: Column {
        id: uploadColumn

        spacing: 8

        Loader {
            width: parent.width
            height: active ? implicitHeight : 0
            active: control.listType !== "picture-card"
            sourceComponent: control.triggerDelegate || defaultTrigger

            onLoaded: if ("uploadControl" in item)
                item.uploadControl = control
        }
        Loader {
            width: parent.width
            height: active ? implicitHeight : 0
            active: control.defaultDelegate !== null
            sourceComponent: control.defaultDelegate

            onLoaded: if ("uploadControl" in item)
                item.uploadControl = control
        }
        Flow {
            id: fileFlow

            spacing: 8
            width: parent.width
            objectName: "uploadFileFlow"

            Repeater {
                model: control.showFileList ? control.fileList : []
                delegate: Loader {
                    id: fileLoader

                    readonly property var file: modelData
                    readonly property int fileIndex: index

                    height: implicitHeight
                    width: control.listType === "picture-card" ? control.pictureCardSize : fileFlow.width
                    sourceComponent: control.fileDelegate
                        || (control.listType === "picture-card" ? pictureCard : fileRow)

                    onLoaded: {
                        if ("file" in item)
                            item.file = Qt.binding(function() {
                                return fileLoader.file
                            })
                        if ("fileIndex" in item)
                            item.fileIndex = Qt.binding(function() {
                                return fileLoader.fileIndex
                            })
                        if ("uploadControl" in item)
                            item.uploadControl = control
                    }
                }
            }
            Loader {
                width: active ? control.pictureCardSize : 0
                height: active ? control.pictureCardSize : 0
                sourceComponent: control.triggerDelegate || pictureTrigger
                active: control.listType === "picture-card"
                    && (control.limit <= 0 || control.fileList.length < control.limit)

                onLoaded: if ("uploadControl" in item)
                    item.uploadControl = control
            }
        }
        Loader {
            width: parent.width
            height: implicitHeight
            sourceComponent: control.tipDelegate || defaultTip
        }
        EText {
            width: parent.width
            text: control.lastError
            wrapMode: Text.WordWrap
            visible: text.length > 0
            color: EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Danger)
        }
        EProgress {
            height: 4
            width: parent.width
            visible: control.uploading
            value: control.fileList.reduce(function(value, file) {
                return file.status === "uploading" ? Number(file.percentage || 0) / 100 : value
            }, 0)
        }
    }

    onRejected: function(message) {
        lastError = message
    }
    onDirectoryChanged: if (internal.fileDialog)
        internal.fileDialog.guard.close()
    Component.onDestruction: if (internal.fileDialog)
        internal.fileDialog.guard.dispose()
    onEnabledChanged: if (!enabled && internal.fileDialog)
        internal.fileDialog.guard.close()
    onFileListChanged: {
        if (!Array.isArray(fileList))
            fileList = []
        const active = internal.activeFile
        if (!active)
            return
        const index = fileIndex(active)
        if (index < 0 || String(fileList[index].url) !== String(active.url))
            internal.cancelActive(internal.queue)
    }

    QtObject {
        id: internal

        property var queue: []
        property int revision: 0
        property bool busy: false
        property var request: null
        property var activeFile: null
        property var fileDialog: null
        property int nativeRevision: -1
        property double nextUid: Date.now()

        function notifyChange(file) {
            if (!file || control.fileList.indexOf(file) < 0)
                return null
            control.changed(file, control.fileList)
            return file
        }

        function acceptsInfo(info) {
            return info.readable && control.acceptsFile(info.name, info.mimeType)
                && !(control.maxFileSize > 0 && info.size > control.maxFileSize)
        }

        function replaceFile(file, status, error, extra) {
            const index = control.fileIndex(file)
            if (index < 0)
                return null
            const items = control.fileList.slice(0)
            const updated = Object.assign({}, items[index], extra || {}, {status: status, error: error || ""})
            items[index] = updated
            control.fileList = items
            return updated
        }

        function cancelActive(pending) {
            queue = pending
            const current = ++revision
            const previous = request
            request = null
            activeFile = null
            uploader.cancel()
            if (previous && typeof previous.abort === "function") {
                try {
                    previous.abort()
                } catch (error) {
                    control.lastError = String(error)
                }
            }
            control.fileList.forEach(function(file) {
                if (current === revision && file.status === "uploading")
                    control.updateFile(file, "ready", "", {percentage: 0})
            })
            if (current !== revision)
                return
            busy = false
            if (queue.length)
                Qt.callLater(control.uploadNext)
        }
    }
    DropArea {
        anchors.fill: parent
        enabled: control.enabled && control.drag

        onEntered: function(drag) { drag.accepted = drag.hasUrls }
        onDropped: function(drop) {
            if (drop.hasUrls
                && (control.directory ? control.addDirectories(drop.urls) : control.addFiles(drop.urls)))
                drop.acceptProposedAction()
        }
    }
    FileUploader {
        id: uploader

        language: control.effectiveLanguage

        onBusyChanged: if (!busy && !internal.activeFile && internal.queue.length > 0)
            Qt.callLater(control.uploadNext)
        onFinished: function(file, success, status, response, error) {
            if (internal.nativeRevision === internal.revision)
                control.finishUpload(file, success, response, error)
        }
        onProgressChanged: {
            const index = internal.activeFile ? control.fileIndex(internal.activeFile) : -1
            if (index >= 0 && progress > 0 && control.fileList[index].status === "uploading"
                && internal.nativeRevision === internal.revision)
                control.updateProgress(internal.activeFile, progress * 100)
        }
    }
    Component {
        id: fileDialogComponent

        FileDialog {
            id: fileDialog

            readonly property PrivateControls.FileDialogGuard guard: PrivateControls.FileDialogGuard {
                dialog: fileDialog
            }

            objectName: "uploadFileDialog"
            selectFolder: control.directory
            nameFilters: control.nameFilters
            selectMultiple: !control.directory && control.multiple
            title: EControlConfig.textFor(control, "SelectFiles", ELocale.texts)

            onAccepted: if (!guard.retired && !guard.closing)
                control.directory ? control.addDirectories([fileUrl]) : control.addFiles(fileUrls)
        }
    }
    Component {
        id: defaultTrigger

        EButton {
            styleType: EStyle.Primary
            objectName: "uploadSelectButton"
            text: EControlConfig.textFor(control, "SelectFiles", ELocale.texts)

            onClicked: control.open()
        }
    }
    Component {
        id: defaultTip

        EText {
            wrapMode: Text.WordWrap
            color: EPaletteManager.ThemePalette.textSecondary(ETheme.dark)
            visible: control.action.length === 0 && typeof control.httpRequest !== "function"
            text: visible ? EControlConfig.textFor(control, "SelectFilesAndSetTheActionUpload", ELocale.texts)
                : ""
        }
    }
    Component {
        id: pictureTrigger

        EButton {
            iconSource: EIcons.PLUS
            objectName: "uploadPictureTrigger"

            onClicked: control.open()
        }
    }
    Component {
        id: fileRow

        Row {
            property var file
            property int fileIndex: -1

            spacing: 8
            objectName: "uploadFileRow_" + fileIndex
            height: Math.max(40, childrenRect.height)

            Image {
                width: 40
                height: 40
                fillMode: Image.PreserveAspectFit
                visible: control.listType === "picture"
                source: visible && parent.file ? parent.file.url : ""

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: control.previewed(parent.parent.file)
                }
            }
            EText {
                elide: Text.ElideMiddle
                verticalAlignment: Text.AlignVCenter
                height: EDefaultConfig.controlHeight(EStyle.Medium)
                text: parent.file ? parent.file.name || String(parent.file.url || "") : ""
                width: Math.max(0, parent.width - uploadAction.width - removeAction.width - 16
                    - (control.listType === "picture" ? 48 : 0))
            }
            EButton {
                id: uploadAction

                textButton: true
                loading: parent.file && parent.file.status === "uploading"
                enabled: !control.uploading && parent.file && parent.file.status !== "success"
                text: parent.file && parent.file.status === "success"
                    ? EControlConfig.textFor(control, "Uploaded", ELocale.texts)
                    : (parent.file && parent.file.status === "error"
                        ? EControlConfig.textFor(control, "Retry", ELocale.texts)
                        : EControlConfig.textFor(control, "Upload2", ELocale.texts))

                onClicked: control.upload(parent.fileIndex)
            }
            EButton {
                id: removeAction

                textButton: true
                text: EControlConfig.textFor(control, "Delete", ELocale.texts)

                onClicked: control.removeFile(parent.fileIndex)
            }
        }
    }
    Component {
        id: pictureCard

        ERectangle {
            id: card

            property var file
            property int fileIndex: -1

            radius: 6
            border.width: 1
            implicitHeight: control.pictureCardSize
            objectName: "uploadFileCard_" + fileIndex
            color: EPaletteManager.ThemePalette.surfaceComponent(ETheme.dark)
            border.color: EPaletteManager.ThemePalette.borderDefault(ETheme.dark)

            Image {
                x: 8
                y: 8
                fillMode: Image.PreserveAspectFit
                width: Math.max(0, parent.width - 16)
                source: card.file ? card.file.url : ""
                height: Math.max(0, parent.height - 56)

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    objectName: "uploadPreview_" + card.fileIndex

                    onClicked: control.previewed(card.file)
                }
            }
            EText {
                x: 8
                height: 18
                y: parent.height - 46
                elide: Text.ElideMiddle
                width: parent.width - 16
                horizontalAlignment: Text.AlignHCenter
                text: card.file ? card.file.name || String(card.file.url || "") : ""
            }
            Row {
                spacing: 4
                y: parent.height - height - 4
                anchors.horizontalCenter: parent.horizontalCenter

                EButton {
                    textButton: true
                    size: EStyle.Small
                    loading: card.file && card.file.status === "uploading"
                    enabled: !control.uploading && card.file && card.file.status !== "success"
                    text: card.file && card.file.status === "success"
                        ? EControlConfig.textFor(control, "Uploaded", ELocale.texts)
                        : EControlConfig.textFor(control, "Upload2", ELocale.texts)

                    onClicked: control.upload(card.fileIndex)
                }
                EButton {
                    textButton: true
                    size: EStyle.Small
                    objectName: "uploadDelete_" + card.fileIndex
                    text: EControlConfig.textFor(control, "Delete", ELocale.texts)

                    onClicked: control.removeFile(card.fileIndex)
                }
            }
            EProgress {
                x: 4
                height: 3
                width: parent.width - 8
                y: parent.height - height
                visible: card.file && card.file.status === "uploading"
                value: card.file ? Number(card.file.percentage || 0) / 100 : 0
            }
        }
    }
}
