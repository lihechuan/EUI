import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property bool busy: false
    property var attachments: []
    property bool clearOnSend: true
    property bool sendOnEnter: true
    property alias text: editor.text
    property bool allowAttachments: true
    property alias placeholderText: editor.placeholderText

    readonly property alias input: editor
    readonly property bool canSend: enabled && !busy && !editor.inputMethodComposing
        && (text.trim().length > 0 || (Array.isArray(attachments) && attachments.length > 0))

    signal stopRequested()
    signal attachRequested()
    signal sent(string text, var attachments)

    function attach(file) {
        if (!enabled || !allowAttachments || !file || !Array.isArray(attachments))
            return false
        attachments = attachments.concat([file])
        return true
    }

    function send() {
        if (!canSend)
            return false
        const message = text
        const files = Array.isArray(attachments) ? attachments.slice() : []
        if (clearOnSend) {
            editor.clear()
            attachments = []
        }
        sent(message, files)
        return true
    }

    function removeAttachment(index) {
        if (!enabled || !Number.isInteger(index) || !Array.isArray(attachments)
            || index < 0 || index >= attachments.length)
            return false
        const next = attachments.slice()
        next.splice(index, 1)
        attachments = next
        return true
    }

    implicitWidth: 440
    implicitHeight: editor.implicitHeight + (files.visible ? files.implicitHeight + 6 : 0)

    Flow {
        id: files

        spacing: 6
        width: control.width
        visible: items.count > 0

        Repeater {
            id: items

            model: Array.isArray(control.attachments) ? control.attachments : []

            ETag {
                closable: true
                text: String(modelData && modelData.name || modelData || "").split(/[\\/]/).pop()

                onClosed: control.removeAttachment(index)
            }
        }
    }
    ETextArea {
        id: editor

        textFormat: TextEdit.PlainText
        autosize: ({minRows: 2, maxRows: 6})
        y: files.visible ? files.height + 6 : 0
        placeholderText: ELocale.texts.ChatDraft
        width: Math.max(0, control.width - buttons.width - 8)

        Keys.onPressed: function(event) {
            if (inputMethodComposing || (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter))
                return
            const submit = control.sendOnEnter ? event.modifiers === Qt.NoModifier
                : event.modifiers === Qt.ControlModifier
            if (submit) {
                event.accepted = true
                if (!event.isAutoRepeat)
                    control.send()
            }
        }
    }
    Row {
        id: buttons

        spacing: 6
        anchors.right: parent.right
        anchors.bottom: editor.bottom

        EButton {
            text: "+"
            visible: control.allowAttachments
            Accessible.name: ELocale.texts.ChatAttach

            onClicked: control.attachRequested()
        }
        EButton {
            enabled: control.busy || control.canSend
            styleType: control.busy ? EStyle.Danger : EStyle.Primary
            text: control.busy ? ELocale.texts.Stop : ELocale.texts.ChatSend

            onClicked: control.busy ? control.stopRequested() : control.send()
        }
    }
}
