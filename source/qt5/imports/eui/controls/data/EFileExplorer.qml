import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property url rootFolder: ""
    property bool showTree: true
    property bool showPreview: true

    readonly property alias path: browser.path
    readonly property alias entries: browser.entries
    readonly property alias errorString: browser.error
    readonly property alias previewText: browser.previewText
    readonly property alias selectedUrl: browser.selectedUrl
    readonly property alias currentFolder: browser.currentFolder

    signal selected(url file)
    signal navigated(url folder)
    signal rejected(url location)

    function refresh() {
        tree.model = folders(rootFolder)
        return open(currentFolder)
    }

    function up() {
        return browser.parentUrl.toString().length > 0 && open(browser.parentUrl)
    }

    function folders(location) {
        const result = browser.inspect(rootFolder, location)
        return result.entries ? result.entries.filter(function(e) { return e.directory }) : []
    }

    function reset() {
        browser.entries = []
        browser.previewText = ""
        browser.path = ""
        browser.selectedUrl = ""
        browser.parentUrl = ""
        browser.currentFolder = ""
        browser.error = ""
        tree.model = []
        if (rootFolder.toString()) {
            tree.model = folders(rootFolder)
            open(rootFolder)
        }
    }

    function open(location) {
        if (!enabled || !rootFolder.toString().length)
            return false
        const result = browser.inspect(rootFolder, location)
        if (!result.url) {
            browser.error = ELocale.texts.FileUnavailable
            rejected(location)
            return false
        }
        browser.error = ""
        if (result.file) {
            browser.selectedUrl = result.url
            browser.previewText = result.binary ? ELocale.texts.BinaryFile.arg(result.size)
                : result.text + (result.truncated ? "\n…" : "")
            selected(result.url)
        } else {
            browser.entries = result.entries
            browser.currentFolder = result.url
            browser.path = result.path
            browser.parentUrl = result.parentUrl
            browser.selectedUrl = ""
            browser.previewText = ""
            tree.currentKey = result.url.toString()
            navigated(result.url)
        }
        return true
    }

    implicitWidth: 690
    implicitHeight: 310

    Component.onCompleted: {
        browser.initialized = true
        reset()
    }
    onRootFolderChanged: if (browser && browser.initialized)
        reset()

    FileBrowser {
        id: browser

        property var entries: []
        property string path: ""
        property string error: ""
        property url parentUrl: ""
        property url selectedUrl: ""
        property url currentFolder: ""
        property string previewText: ""
        property bool initialized: false
    }
    Row {
        id: toolbar

        spacing: 6
        width: parent.width

        EButtonGroup {
            id: actions

            size: EStyle.Small

            EButton {
                text: "⌂"
                Accessible.name: ELocale.texts.FileRoot
                enabled: !!control.rootFolder.toString()

                onClicked: control.open(control.rootFolder)
            }
            EButton {
                text: "↑"
                enabled: !!browser.parentUrl.toString()
                Accessible.name: ELocale.texts.FileParent

                onClicked: control.up()
            }
            EButton {
                text: "↻"
                Accessible.name: ELocale.texts.FileRefresh
                enabled: !!control.currentFolder.toString()

                onClicked: control.refresh()
            }
        }
        EInput {
            readOnly: true
            size: EStyle.Small
            text: control.path
            placeholderText: ELocale.texts.FileRoot
            width: Math.max(0, parent.width - actions.width - 6)
        }
    }
    Row {
        spacing: 6
        width: parent.width
        y: toolbar.height + 8
        height: Math.max(0, parent.height - y)

        ETree {
            id: tree

            lazy: true
            height: parent.height
            highlightCurrent: true
            visible: control.showTree
            width: Math.floor(parent.width * 0.24)
            load: function(node, resolve) { resolve(control.folders(node ? node.url : control.rootFolder)) }

            onNodeSelected: function(node) { control.open(node.url) }
        }
        ListView {
            id: files

            clip: true
            height: parent.height
            model: control.entries
            ScrollBar.vertical: ScrollBar {}
            width: Math.max(0, parent.width - (tree.visible ? tree.width + 6 : 0)
                - (preview.visible ? preview.width + 6 : 0))
            delegate: ItemDelegate {
                height: 32
                width: files.width
                highlighted: control.selectedUrl.toString() === modelData.id
                contentItem: EText {
                    elide: Text.ElideMiddle
                    textFormat: Text.PlainText
                    verticalAlignment: Text.AlignVCenter
                    text: (modelData.directory ? "▸  " : "    ") + modelData.label
                }

                onClicked: control.open(modelData.url)
            }
        }
        ETextArea {
            id: preview

            clip: true
            readOnly: true
            selectByMouse: true
            adaptiveHeight: false
            height: parent.height
            text: control.previewText
            visible: control.showPreview
            textFormat: TextEdit.PlainText
            width: Math.floor(parent.width * 0.36)
            placeholderText: ELocale.texts.FilePreview
        }
    }
    EText {
        type: "danger"
        visible: !!text
        anchors.centerIn: parent
        text: control.errorString
    }
}
