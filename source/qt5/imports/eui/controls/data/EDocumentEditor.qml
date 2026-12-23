import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property bool readOnly: false
    property alias header: top.text
    property alias html: editor.text
    property bool previewOnly: false
    property alias footer: bottom.text
    property bool splitView: width >= 770

    readonly property alias editor: editor
    readonly property alias preview: proof
    readonly property alias fileUrl: io.fileUrl
    readonly property alias errorString: io.error
    readonly property alias partialImport: io.partial
    readonly property alias pageCount: proof.pageCount

    signal saved(url file)
    signal loaded(url file)
    signal failed(string message)

    function exportPdf(url) {
        return proof.exportPdf(url)
    }

    function reject(message) {
        io.error = message
        failed(message)
        return false
    }

    function openDocx(url) {
        const result = io.readDocx(url)
        if (!result.ok)
            return reject(ELocale.texts.DocOpenFailure)
        io.error = ""
        io.fileUrl = url
        io.partial = !!result.partial
        header = result.header
        footer = result.footer
        html = result.html
        loaded(io.fileUrl)
        return true
    }

    function saveDocx(url, overwrite) {
        if (!enabled || readOnly || !url)
            return false
        if (io.partial && (overwrite || String(url) === io.fileUrl.toString()))
            return reject(ELocale.texts.DocPartial)
        const content = {html: html, header: header, footer: footer, overwrite: overwrite === true}
        const result = io.writeDocx(url, content)
        if (!result.ok)
            return reject(ELocale.texts.DocSaveFailure)
        io.error = ""
        io.fileUrl = url
        saved(io.fileUrl)
        return true
    }

    implicitWidth: 840
    implicitHeight: 440

    DocumentIO {
        id: io

        property url fileUrl: ""
        property string error: ""
        property bool partial: false
    }
    EText {
        id: warning

        width: parent.width
        wrapMode: Text.Wrap
        visible: text.length > 0
        type: control.errorString ? "danger" : "warning"
        text: control.errorString || (control.partialImport ? ELocale.texts.DocPartial : "")
    }
    EButton {
        id: mode

        size: EStyle.Small
        visible: !control.splitView
        y: warning.visible ? warning.height + 6 : 0
        text: control.previewOnly ? ELocale.texts.DocEdit : ELocale.texts.DocPreview

        onClicked: control.previewOnly = !control.previewOnly
    }
    Item {
        id: body

        width: control.width
        height: Math.max(0, control.height - y)
        y: mode.y + (mode.visible ? mode.height + 8 : 0)

        Column {
            id: writing

            spacing: 6
            height: parent.height
            visible: control.splitView || !control.previewOnly
            width: control.splitView ? Math.floor(parent.width * 0.53) : parent.width

            EInput {
                id: top

                size: EStyle.Small
                width: parent.width
                readOnly: control.readOnly
                placeholderText: ELocale.texts.DocHeader
            }
            ETextEditor {
                id: editor

                width: parent.width
                showToolbar: !readOnly
                readOnly: control.readOnly
                height: Math.max(0, parent.height - top.height - bottom.height - 12)
            }
            EInput {
                id: bottom

                size: EStyle.Small
                width: parent.width
                readOnly: control.readOnly
                placeholderText: ELocale.texts.DocFooter
            }
        }
        EPrintPreview {
            id: proof

            html: control.html
            height: parent.height
            footer: control.footer
            header: control.header
            width: Math.max(0, parent.width - x)
            x: control.splitView ? writing.width + 8 : 0
            visible: control.splitView || control.previewOnly
            zoom: Math.min(1, Math.max(0.25, (width - 24) / 794))
        }
    }
}
