import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control
    default property alias content: permanent.data

    property string text: ""
    property int timeout: 3000

    readonly property alias message: timer.message
    readonly property string displayText: message || text

    signal messageExpired()

    function clearMessage() {
        timer.stop()
        timer.message = ""
    }

    function showMessage(value, duration) {
        const delay = duration === undefined ? timeout : duration
        if (!Number.isInteger(delay) || delay < 0 || delay > 2147483647)
            return false
        timer.stop()
        timer.message = String(value || "")
        if (delay > 0 && timer.message) {
            timer.interval = delay
            timer.start()
        }
        return true
    }

    implicitWidth: 480
    horizontalPadding: 10
    background: ERectangle {
        radius: 0
        border.width: 1
    }
    implicitHeight: Math.max(30, permanent.implicitHeight + 8)
    contentItem: Item {
        EText {
            font.pixelSize: 12
            elide: Text.ElideRight
            text: control.displayText
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - permanent.width - 10)
        }
        Row {
            id: permanent

            spacing: 12
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Timer {
        id: timer

        property string message: ""

        onTriggered: {
            message = ""
            control.messageExpired()
        }
    }
}
